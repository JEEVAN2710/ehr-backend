// Mail Service - Supports both Resend SDK and SMTP (Nodemailer)
//
// Usage:
// - Set RESEND_API_KEY to use Resend SDK (recommended for cloud deployments like Render)
// - Set SMTP_HOST, SMTP_USER, SMTP_PASS to use SMTP (for local dev or standard mail servers)
// - If both are set, Resend is tried first with SMTP fallback
// - If neither is configured, emails/OTPs are logged to console (development mode)

import { Resend } from 'resend';
import nodemailer from 'nodemailer';
import dotenv from 'dotenv';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Load backend/.env even if the process is started from the repository root
dotenv.config();
if (!process.env.SMTP_HOST && !process.env.RESEND_API_KEY) {
  dotenv.config({ path: path.resolve(__dirname, '../../.env') });
}

// Check which email methods are configured
const isResendConfigured = () => !!process.env.RESEND_API_KEY;
const isSmtpConfigured = () =>
  !!process.env.SMTP_HOST && !!process.env.SMTP_USER && !!process.env.SMTP_PASS;

let resendClient = null;
let transporter = null;
let smtpConfigSummary = null;

function initMailClients() {
  if (isResendConfigured()) {
    resendClient = new Resend(process.env.RESEND_API_KEY);
    console.log('📧 Email configured: Resend SDK');
  }

  if (isSmtpConfigured()) {
    const smtpPort = parseInt(process.env.SMTP_PORT || '587', 10);
    const isSecure = process.env.SMTP_SECURE === 'true' || smtpPort === 465;
    const smtpPass = process.env.SMTP_PASS.replace(/\s+/g, '');

    transporter = nodemailer.createTransport({
      host: process.env.SMTP_HOST,
      port: smtpPort,
      secure: isSecure,
      auth: {
        user: process.env.SMTP_USER,
        pass: smtpPass,
      },
      connectionTimeout: 15000,
      greetingTimeout: 10000,
      socketTimeout: 15000,
      tls: {
        minVersion: 'TLSv1.2',
        rejectUnauthorized: true,
      },
    });

    smtpConfigSummary = `${process.env.SMTP_HOST}:${smtpPort} (secure=${isSecure})`;
    console.log(`📧 Email configured: SMTP ${smtpConfigSummary}`);
  }

  if (!resendClient && !transporter) {
    console.log('⚠️  No email service configured - OTPs will be logged to console');
  }
}

initMailClients();

function logSmtpHint(error) {
  if (error.code === 'EAUTH' || error.responseCode === 535) {
    console.error('   → Auth failed: use a Gmail App Password (16 chars), not your regular password.');
  } else if (error.code === 'ETIMEDOUT' || error.code === 'ESOCKET') {
    console.error('   → Connection timed out: cloud hosts like Render often block outbound SMTP (587/465). Use RESEND_API_KEY instead.');
  } else if (error.code === 'ECONNREFUSED') {
    console.error('   → Connection refused: check SMTP_HOST and SMTP_PORT.');
  }
}

export const sendMail = async ({ to, subject, text, html }) => {
  const resendFrom = process.env.RESEND_FROM || process.env.MAIL_FROM || 'onboarding@resend.dev';
  const smtpFrom = process.env.MAIL_FROM || process.env.SMTP_USER;

  // Extract OTP code if present (for fallback logging)
  const otpMatch = text ? text.match(/Your OTP code is: (\d{6})/) : null;

  let lastError = null;

  // Method 1: Resend SDK (preferred for cloud deployments)
  if (resendClient) {
    try {
      const { data, error } = await resendClient.emails.send({
        from: resendFrom,
        to,
        subject,
        text,
        html,
      });
      if (error) {
        throw new Error(error.message || 'Resend API error');
      }
      console.log(`✅ Email sent via Resend to ${to} (ID: ${data?.id})`);
      return { messageId: data?.id };
    } catch (error) {
      lastError = error;
      console.error('❌ Resend email failed:', error.message);
      if (transporter) {
        console.log('↪️  Falling back to SMTP...');
      }
    }
  }

  // Method 2: SMTP / Nodemailer
  if (transporter) {
    try {
      const info = await transporter.sendMail({
        from: smtpFrom,
        to,
        subject,
        text,
        html,
      });
      console.log(`✅ Email sent via SMTP to ${to} (ID: ${info.messageId})`);
      return { messageId: info.messageId };
    } catch (error) {
      lastError = error;
      console.error(`❌ SMTP email failed (${error.code || 'ERROR'}):`, error.message);
      logSmtpHint(error);
    }
  }

  // If a real transport was configured and failed, log OTP fallback and rethrow
  if (lastError) {
    if (otpMatch) {
      console.log(`\n🔐 OTP CODE (Email failed): ${otpMatch[1]}\n`);
    }
    throw lastError;
  }

  // Method 3: Development mode - log to console
  console.log('\n' + '='.repeat(60));
  console.log('📧 MAIL (Development Mode - No Email Service Configured)');
  console.log('='.repeat(60));
  console.log(`  To: ${to}`);
  console.log(`  Subject: ${subject}`);

  if (otpMatch) {
    console.log('\n' + '🔐 OTP CODE (COPY THIS):');
    console.log('  ┌─────────────┐');
    console.log(`  │   ${otpMatch[1]}   │`);
    console.log('  └─────────────┘');
  }

  if (text) console.log(`\n  Full Text: ${text}`);
  console.log('='.repeat(60) + '\n');

  return { messageId: 'dev-log' };
};

export const verifySMTP = async () => {
  const results = {};

  if (resendClient) {
    results.resend = { ok: true };
  }

  if (transporter) {
    try {
      await transporter.verify();
      results.smtp = { ok: true, server: smtpConfigSummary };
    } catch (error) {
      console.error(`❌ SMTP verify failed (${error.code || 'ERROR'}):`, error.message);
      logSmtpHint(error);
      results.smtp = { ok: false, server: smtpConfigSummary, error: error.message, code: error.code };
    }
  }

  if (!resendClient && !transporter) {
    return { configured: false };
  }

  if (results.resend?.ok) {
    return { configured: true, ok: true, method: 'resend', ...results };
  }

  if (results.smtp) {
    return {
      configured: true,
      ok: results.smtp.ok,
      method: 'smtp',
      ...(results.smtp.error && { error: results.smtp.error }),
      ...(results.smtp.code && { code: results.smtp.code }),
      ...results,
    };
  }

  return { configured: false };
};

export { isResendConfigured, isSmtpConfigured };

export default { sendMail, verifySMTP, isResendConfigured, isSmtpConfigured };
