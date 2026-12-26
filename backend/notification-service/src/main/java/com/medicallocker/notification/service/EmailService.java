package com.medicallocker.notification.service;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

/**
 * Service responsible for sending emails via SMTP.
 *
 * <p>Uses Spring's {@link JavaMailSender} abstraction, which is
 * configured through {@code application.yml} and environment variables.
 * Supports both plain-text and HTML email content.</p>
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class EmailService {

    private final JavaMailSender mailSender;

    @Value("${app.mail.from}")
    private String fromAddress;

    /**
     * Sends an email to the specified recipient.
     *
     * @param to      the recipient email address
     * @param subject the email subject line
     * @param body    the email body (supports HTML)
     * @throws MessagingException if the message cannot be constructed
     * @throws MailException      if the message cannot be sent via SMTP
     */
    public void sendEmail(String to, String subject, String body)
            throws MessagingException, MailException {

        log.info("Sending email to: {} with subject: {}", to, subject);

        MimeMessage mimeMessage = mailSender.createMimeMessage();
        MimeMessageHelper helper = new MimeMessageHelper(mimeMessage, true, "UTF-8");

        helper.setFrom(fromAddress);
        helper.setTo(to);
        helper.setSubject(subject);
        helper.setText(body, true); // Enable HTML content

        mailSender.send(mimeMessage);

        log.info("Email sent successfully to: {}", to);
    }

    /**
     * Sends an OTP verification email with a styled HTML template.
     *
     * @param to  the recipient email address
     * @param otp the one-time password code
     * @throws MessagingException if the message cannot be constructed
     * @throws MailException      if the message cannot be sent via SMTP
     */
    public void sendOtpEmail(String to, String otp) throws MessagingException, MailException {
        String subject = "MedicalLocker - Your OTP Code";
        String body = buildOtpEmailBody(otp);
        sendEmail(to, subject, body);
    }

    /**
     * Builds a styled HTML email body for OTP verification.
     *
     * @param otp the one-time password code
     * @return the formatted HTML string
     */
    private String buildOtpEmailBody(String otp) {
        return """
                <!DOCTYPE html>
                <html>
                <head>
                    <style>
                        body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
                        .container { max-width: 500px; margin: 0 auto; background: #ffffff; border-radius: 8px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
                        .header { text-align: center; color: #2c3e50; margin-bottom: 20px; }
                        .otp-code { text-align: center; font-size: 32px; font-weight: bold; color: #3498db; letter-spacing: 8px; margin: 20px 0; padding: 15px; background: #ecf0f1; border-radius: 5px; }
                        .footer { text-align: center; color: #95a5a6; font-size: 12px; margin-top: 20px; }
                    </style>
                </head>
                <body>
                    <div class="container">
                        <h2 class="header">MedicalLocker Verification</h2>
                        <p>Hello,</p>
                        <p>Your one-time password (OTP) for MedicalLocker is:</p>
                        <div class="otp-code">%s</div>
                        <p>This code is valid for <strong>10 minutes</strong>. Do not share this code with anyone.</p>
                        <p>If you did not request this code, please ignore this email or contact support.</p>
                        <div class="footer">
                            <p>&copy; 2026 MedicalLocker. All rights reserved.</p>
                        </div>
                    </div>
                </body>
                </html>
                """.formatted(otp);
    }
}
