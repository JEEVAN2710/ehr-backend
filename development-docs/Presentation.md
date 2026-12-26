# MediLocker — Complete Project Presentation Guide

> **Prepared for:** External Viva / Project Evaluation  
> **Date:** April 12, 2026  
> **Project Title:** MediLocker — A Cloud-Based Electronic Health Record Management System with Blockchain-Backed Audit Trail  

---

## 📋 Table of Contents

1. [Project Introduction & Motivation](#1-project-introduction--motivation)
2. [Problem Statement](#2-problem-statement)
3. [Objectives](#3-objectives)
4. [Literature Survey & Research Gap](#4-literature-survey--research-gap)
5. [Proposed System — Architecture Overview](#5-proposed-system--architecture-overview)
6. [Technology Stack — Detailed Breakdown](#6-technology-stack--detailed-breakdown)
7. [Frontend — React Web Application](#7-frontend--react-web-application)
8. [Backend — Node.js REST API](#8-backend--nodejs-rest-api)
9. [Database Design — MongoDB Atlas](#9-database-design--mongodb-atlas)
10. [File Storage — Cloudflare R2](#10-file-storage--cloudflare-r2)
11. [Security Mechanisms — In Detail](#11-security-mechanisms--in-detail)
12. [Blockchain Integration — Hyperledger Fabric](#12-blockchain-integration--hyperledger-fabric)
13. [Solidity Smart Contract — Polygon (Alternative)](#13-solidity-smart-contract--polygon-alternative)
14. [NFC Smart Card Integration](#14-nfc-smart-card-integration)
15. [Key Features — Functional Walkthrough](#15-key-features--functional-walkthrough)
16. [Algorithms Used](#16-algorithms-used)
17. [API Design](#17-api-design)
18. [Deployment Architecture](#18-deployment-architecture)
19. [Results & Performance Metrics](#19-results--performance-metrics)
20. [Comparison with Existing Systems](#20-comparison-with-existing-systems)
21. [Conclusion & Future Scope](#21-conclusion--future-scope)
22. [Potential Q&A (Questions & Answers)](#22-potential-qa-questions--answers)

---

## 1. Project Introduction & Motivation

### What is MediLocker?

MediLocker is a **secure, cloud-based Electronic Health Record (EHR) management system** that gives patients full ownership and control over their medical data. Unlike traditional hospital-controlled EHR systems, MediLocker puts the **patient in charge** — doctors must request permission, and only the patient can approve or deny access.

### Why did we build this?

Every year, thousands of patients arrive at emergency rooms **unconscious, unresponsive, or unable to communicate**. In those critical first minutes:
- Doctors don't know the patient's **blood group**.
- They don't know existing **allergies** (which could cause fatal reactions).
- They don't know **current medications** or **pre-existing conditions**.

The information exists — but it's **locked away** in hospital databases, paper files, or apps that need passwords and internet. MediLocker solves this by combining:

1. A **cloud-based EHR platform** for everyday health record management
2. A **physical NFC smart card** that provides **instant offline emergency access**
3. A **blockchain audit trail** that guarantees data has never been tampered with

### The Unique Innovation — NFC Adaptive Display

When someone taps the patient's NFC card on their phone, the system automatically adapts based on the device:

| Scenario | What Happens |
|----------|-------------|
| **No app installed** | Opens a web page showing basic emergency info (name, blood group, allergies, emergency contact) — works on any smartphone |
| **App installed but not open** | Shows a styled "card-style" summary with profile photo and verified identity |
| **Full access** | Displays complete emergency profile — allergy list, chronic conditions, surgical history, medications, multiple emergency contacts |

**This three-tier adaptive display is not found in any existing system worldwide.**

---

## 2. Problem Statement

Current EHR systems suffer from five critical gaps:

| # | Gap | Details |
|---|-----|---------|
| 1 | **No NFC + EHR + Blockchain combo** | Khushi Baby uses NFC but has no blockchain. MedRec uses blockchain but no NFC. No system combines all three. |
| 2 | **Emergency access is broken** | Existing systems require login, app installation, or internet — unavailable during actual emergencies. |
| 3 | **No blockchain in Indian EHRs** | ABDM mandates consent but provides no tamper-proof verification mechanism. |
| 4 | **Adaptive NFC display unexplored** | No system adapts its interface based on the receiving device's capabilities. |
| 5 | **Cost barrier** | Enterprise systems like Epic/Cerner cost ₹4–8 crore ($500K–$10M), excluding small clinics. |

**MediLocker addresses ALL five gaps.**

---

## 3. Objectives

1. Enable **instant emergency medical data access** via NFC card tap — no app, no internet, no password needed.
2. Implement **three adaptive display modes** that adjust based on the receiving device.
3. Build a **patient-centric permission system** where doctors must request and patients approve access.
4. Maintain a **tamper-proof blockchain audit trail** using Hyperledger Fabric — every access is permanently recorded.
5. Support **time-limited QR code sharing** for emergency and temporary access scenarios.
6. Provide **role-based access control** for four user types — Patient, Doctor, Lab Assistant, Admin.
7. Achieve enterprise-level functionality at **$0–$200/month** deployment cost.

---

## 4. Literature Survey & Research Gap

### Global Literature Reviewed (8 Papers)

| Paper | Year | Key Finding |
|-------|------|-------------|
| 25 Years of EHR Implementation | 2025 | Seven strategies for effective EHR rollout; adaptability is critical |
| Improving Healthcare by Unifying EMR | 2024 | Unified EMR with AI transforms healthcare; blockchain needed for data provenance |
| Technological Progress in EHR | 2021 | Mobile/cloud critical for scalable EHR; security remains a concern |
| ePHR Adoption in US Elders | 2025 | User-friendly design drives adoption |
| TAM/UTAUT-based EPHR Adoption | 2025 | Digital literacy and ease-of-use are key factors |
| Improving EHR: Getting What We Need | 2013 | Better clinical decision support needed |
| Strategies to Boost EHR Efficiency | 2025 | UI/UX and workflow automation are essential |
| Benefits & Drawbacks of EHR | 2011 | EHRs are beneficial but privacy risks remain high |

### Existing Indian Systems Reviewed

| System | What it does | What it lacks |
|--------|-------------|---------------|
| **ABDM (Ayushman Bharat)** | 14-digit ABHA ID linking records across hospitals | No blockchain audit, no NFC, depends on institutional participation |
| **Practo** | ABDM-compliant practice management | No blockchain, no NFC emergency access |
| **Eka Care** | AI-driven clinical documentation | No blockchain implementation, no NFC |
| **Khushi Baby** | NFC wearable pendants for rural maternal health | No full EHR, no blockchain, community worker–only use |

### Research Gap Identified

**No existing system in the world combines NFC emergency access + EHR management + Blockchain audit trail.**

MediLocker is the first to unify all three with an additional unique feature: **adaptive NFC display** that presents different information based on device capability.

---

## 5. Proposed System — Architecture Overview

MediLocker follows a **three-tier architecture** with seven interconnected layers:

```
┌────────────────────────────────────────────────────────────────────┐
│                         ARCHITECTURE                               │
│                                                                    │
│  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐       │
│  │  NFC Access   │     │ User Interfaces│    │  Blockchain   │      │
│  │  Layer        │     │  Layer        │     │  Layer        │      │
│  │ (AES-128 Card)│     │ (React + App) │     │ (Fabric v2.5) │     │
│  └──────┬───────┘     └──────┬───────┘     └──────┬───────┘      │
│         │                     │                     │              │
│         └─────────┬──────────┘                     │              │
│                   ▼                                 │              │
│  ┌──────────────────────────────────────┐          │              │
│  │       Backend API Layer              │◄─────────┘              │
│  │    (Node.js + Express.js)            │                         │
│  │  JWT+RBAC │ Bcrypt │ SHA-256 │ Multer│                         │
│  └──────────────────┬───────────────────┘                         │
│                     │                                              │
│  ┌──────────────────┴───────────────────┐                         │
│  │      Database Layer + Storage        │                         │
│  │  MongoDB Atlas (AES-256) + R2 (S3)   │                         │
│  └──────────────────────────────────────┘                         │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────┐     │
│  │              Security Layer (Cross-Cutting)               │     │
│  │  HTTPS/TLS │ AES-256 at rest │ JWT+HMAC-SHA256 │ Helmet  │     │
│  └──────────────────────────────────────────────────────────┘     │
└────────────────────────────────────────────────────────────────────┘
```

### The 7 Layers Explained

| # | Layer | Purpose |
|---|-------|---------|
| 1 | **NFC Access Layer** | Physical card to digital bridge — AES-128 encrypted card, NDEF payload, 3 adaptive views |
| 2 | **Cloud Storage Layer** | Cloudflare R2 for medical files (PDFs, images, photos), presigned URL access |
| 3 | **User Interfaces Layer** | React Web App + Android App — both communicate via REST API + JWT |
| 4 | **Backend API Layer** | Node.js + Express.js core — JWT/RBAC, bcrypt, SHA-256, multer, OTP |
| 5 | **Database Layer** | MongoDB Atlas (AES-256 at rest) — 6 collections |
| 6 | **Blockchain Layer** | Hyperledger Fabric v2.5 — Go chaincode for immutable audit trail |
| 7 | **Security Layer** | Cross-cutting — HTTPS, AES-256, Helmet.js, rate limiting |

---

## 6. Technology Stack — Detailed Breakdown

### Backend Technologies

| Technology | Version | Purpose | Why We Chose It |
|-----------|---------|---------|-----------------|
| **Node.js** | 18 LTS | Server runtime | Non-blocking I/O, excellent for real-time APIs, single language for full-stack |
| **Express.js** | 4.18 | Web framework | Lightweight, flexible, huge middleware ecosystem |
| **MongoDB Atlas** | — | Cloud database | Document-based NoSQL, flexible schema, free tier for development, auto-scaling |
| **Mongoose** | 7.5 | ODM (Object Document Mapper) | Schema validation, middleware hooks, type casting |
| **jsonwebtoken** | 9.0 | JWT handling | Token generation and verification for stateless auth |
| **bcryptjs** | 2.4 | Password hashing | One-way hashing with salt rounds, industry standard |
| **Nodemailer** | 7.0 | Email service | OTP delivery, notification emails via Gmail SMTP |
| **Helmet.js** | 7.0 | Security headers | Sets HTTP headers to protect against common vulnerabilities |
| **express-rate-limit** | 7.0 | API throttling | Prevents brute-force and DDoS-like attacks |
| **express-validator** | 7.0 | Input validation | Server-side request body validation |
| **@aws-sdk/client-s3** | 3.940 | S3-compatible storage | Uploads/downloads files to Cloudflare R2 |
| **@aws-sdk/s3-request-presigner** | 3.940 | Presigned URLs | Time-limited secure file access links |
| **ethers** | 6.13 | Ethereum/Polygon | Interacting with Solidity smart contract on Polygon |

### Frontend Technologies

| Technology | Version | Purpose |
|-----------|---------|---------|
| **React.js** | 19 | UI library — component-based, virtual DOM, fast rendering |
| **Vite** | 7 | Build tool — fast HMR (Hot Module Replacement), optimized bundles |
| **React Router** | — | Client-side routing — SPA navigation |
| **Lucide React** | — | Icon library — clean, consistent SVG icons |
| **qrcode.react** | — | QR code generation — for temporary record sharing |
| **Axios** | — | HTTP client — API requests with interceptors for JWT |

### Blockchain Technologies

| Technology | Version | Purpose |
|-----------|---------|---------|
| **Hyperledger Fabric** | 2.5 | Private blockchain — permissioned, enterprise-grade, Raft consensus |
| **Go** | — | Chaincode language (smart contract on Fabric) |
| **Docker + WSL 2** | — | Containerization — runs Fabric peer/orderer nodes |
| **Solidity** | 0.8.19 | Alternative smart contract — Polygon public blockchain |
| **Hardhat** | — | Smart contract development framework |

### Deployment

| Component | Platform | Why |
|-----------|----------|-----|
| Backend | **Render** | Free tier, auto-deploy from Git, managed HTTPS |
| Frontend | **Vercel** | Edge CDN, instant deploys, 99.99% uptime |
| Database | **MongoDB Atlas** | Managed cloud DB, auto-scaling, free 512MB tier |
| File Storage | **Cloudflare R2** | S3-compatible, zero egress fees, global CDN |

---

## 7. Frontend — React Web Application

### Project Structure

```
frontend/src/
├── App.jsx                    # Main app with routing
├── main.jsx                   # Entry point
├── index.css                  # Global styles
├── context/
│   └── AuthContext.jsx        # Authentication state management
├── services/
│   └── api.js                 # Axios instance with JWT interceptors
├── components/
│   ├── DashboardLayout.jsx    # Sidebar + header layout wrapper
│   ├── BlockchainAudit.jsx    # Blockchain audit trail timeline
│   ├── FileUpload.jsx         # Drag-and-drop file upload
│   ├── FileList.jsx           # Uploaded files display
│   ├── NotificationBell.jsx   # Notification badge + dropdown
│   ├── NotificationPanel.jsx  # Notification list panel
│   ├── ShareRecordModal.jsx   # Share with specific users
│   ├── ShareQRModal.jsx       # QR code sharing modal
│   ├── ShareAllModal.jsx      # Share all records via token
│   ├── ScanQRModal.jsx        # QR code scanner
│   ├── RequestAccessModal.jsx # Doctor access request form
│   ├── ConfirmModal.jsx       # Confirmation dialog
│   ├── EditUserModal.jsx      # Admin user editing modal
│   ├── UploadPromptModal.jsx  # Patient self-upload prompt
│   ├── LoadingSpinner.jsx     # Loading indicator
│   ├── Modal.jsx              # Reusable modal wrapper
│   ├── Button.jsx             # Styled button component
│   ├── Card.jsx               # Card component
│   ├── Badge.jsx              # Status badge
│   └── Input.jsx              # Styled input component
└── pages/
    ├── LandingPage.jsx        # Public homepage
    ├── FeaturesPage.jsx       # Features display
    ├── AboutPage.jsx          # About page
    ├── ContactPage.jsx        # Contact form
    ├── Login.jsx              # Login form
    ├── Signup.jsx             # Registration with OTP
    ├── Dashboard.jsx          # Role-based dashboard router
    ├── PatientDashboard.jsx   # Patient-specific dashboard
    ├── DoctorDashboard.jsx    # Doctor-specific dashboard
    ├── LabAssistantDashboard.jsx # Lab assistant dashboard
    ├── AdminDashboard.jsx     # Admin dashboard with stats
    ├── Profile.jsx            # User profile management
    ├── CreateRecord.jsx       # Create medical record form
    ├── ViewRecord.jsx         # View record with audit trail
    ├── RecordsList.jsx        # Paginated records list
    ├── UploadRecords.jsx      # File upload page
    ├── AccessRequests.jsx     # Incoming access requests
    ├── MyAccessRequests.jsx   # Outgoing access requests
    ├── SharedRecordsView.jsx  # Public shared records (no auth)
    ├── UserManagement.jsx     # Admin user management
    └── EligibleUploaders.jsx  # Users who can upload for patient
```

### Key Frontend Features

1. **Role-Based Dashboards** — When a user logs in, the system routes them to a dashboard specific to their role:
   - Patients see their records, pending access requests, sharing options
   - Doctors see patient search, create records, access request status
   - Lab Assistants see upload test results interface
   - Admins see user management table, system statistics

2. **Protected Routes** — Every dashboard page is wrapped in a `ProtectedRoute` component that:
   - Checks if the user is authenticated (JWT token exists and is valid)
   - Redirects unauthenticated users to the login page
   - Wraps content in the `DashboardLayout` (sidebar + header)

3. **Public Routes** — Some pages are accessible without login:
   - Landing page, Features, About, Contact
   - **Shared Records View** (`/shared/all/:token`) — anyone with a share token can view records

4. **Auth Context** — A React Context (`AuthContext`) manages authentication state globally:
   - Stores user info, access token, and refresh token
   - Provides `login()`, `logout()`, and `refreshToken()` functions
   - Persists tokens in `localStorage`

5. **Axios Interceptors** — Automatically attach JWT token to every API request, handle token expiry, and trigger logout on 401 errors.

---

## 8. Backend — Node.js REST API

### Project Structure

```
src/
├── app.js                          # Express app configuration, middleware, routes
├── server.js                       # Entry point — DB connect, SMTP verify, start
├── config/
│   ├── db.js                       # MongoDB connection with Mongoose
│   └── aws.js                      # Cloudflare R2 (S3) configuration
├── controllers/
│   ├── authController.js           # Register, login, OTP, profile, password
│   ├── recordController.js         # CRUD for medical records + sharing
│   ├── accessRequestController.js  # Doctor-patient access request workflow
│   ├── uploadController.js         # Presigned URL generation + upload confirm
│   ├── blockchainController.js     # Audit trail, verify integrity, stats
│   ├── adminController.js          # User management, system statistics
│   └── verifyPatientController.js  # Patient ID verification
├── models/
│   ├── User.js                     # User schema (bcrypt pre-save hook)
│   ├── MedicalRecord.js            # Record schema (files, sharing, QR)
│   ├── OTP.js                      # OTP schema (TTL index, attempts)
│   ├── AccessRequest.js            # Access request schema (compound index)
│   ├── AuditLog.js                 # Audit log schema (blockchain ref)
│   └── ShareToken.js               # Share token schema (TTL auto-purge)
├── routes/
│   ├── authRoutes.js               # /api/auth/* with rate limiters
│   ├── recordRoutes.js             # /api/records/* + public share routes
│   ├── accessRequestRoutes.js      # /api/access-requests/*
│   ├── uploadRoutes.js             # /api/upload/*
│   ├── blockchainRoutes.js         # /api/blockchain/*
│   ├── adminRoutes.js              # /api/admin/*
│   └── testRoutes.js               # Test/utility routes
├── middleware/
│   ├── auth.js                     # JWT token verification middleware
│   └── roles.js                    # Role-based authorization middleware
├── services/
│   ├── jwtService.js               # Token generation (access + refresh)
│   ├── otpService.js               # OTP generation, verification, resend
│   ├── mailService.js              # SMTP email sending (Nodemailer)
│   ├── emailService.js             # Email template service
│   ├── blockchainService.js        # Hyperledger Fabric integration
│   ├── s3Service.js                # Cloudflare R2 file operations
│   └── passwordResetService.js     # Password reset token management
└── utils/
    └── validators.js               # Input validation helpers
```

### Server Startup Sequence

When you run `npm start`, the server goes through this sequence:

```
1. Load environment variables (dotenv)
2. Connect to MongoDB Atlas
3. Verify SMTP connection (email service)
4. Initialize blockchain (if BLOCKCHAIN_ENABLED=true)
5. Start Express server on port 4000
```

### Middleware Pipeline

Every request passes through this middleware chain:

```
Request → Helmet (security headers) → CORS → JSON parsing → Rate Limiter → JWT Auth → Role Check → Controller → Response
```

- **Helmet.js** — Adds security headers (X-Frame-Options, CSP, etc.)
- **CORS** — Allows only whitelisted origins
- **JSON Parser** — Limits request body to 5MB
- **Rate Limiter** — 100 requests per 15 minutes per IP
- **JWT Auth** — Verifies access token, extracts user ID and role
- **Role Check** — Ensures user's role has permission for this endpoint

---

## 9. Database Design — MongoDB Atlas

### Six Collections

#### 1. Users Collection

```javascript
{
  firstName: String,          // Required
  lastName: String,           // Required
  email: String,              // Required, unique, indexed
  password: String,           // bcrypt hashed (10 salt rounds)
  role: String,               // 'patient' | 'doctor' | 'labassistant' | 'admin'
  phoneNumber: String,
  dateOfBirth: Date,
  isVerified: Boolean,        // Set to true after OTP verification
  isActive: Boolean,          // Admin can deactivate accounts
  profilePhoto: String,       // Cloudflare R2 URL
  createdAt: Date,
  updatedAt: Date
}
```

#### 2. MedicalRecords Collection

```javascript
{
  patientId: ObjectId,         // Reference to Users collection
  createdBy: ObjectId,         // Doctor/Lab/Patient who created
  title: String,
  description: String,
  recordType: String,          // 'prescription' | 'labtest' | 'scan' | 'report' | 'other'
  files: [{                    // Array of attached files
    fileKey: String,           // R2 storage key
    filename: String,
    contentType: String,
    size: Number
  }],
  sharedWith: [ObjectId],      // Users with access
  qrCode: {                   // QR sharing info
    token: String,
    expiresAt: Date
  },
  createdAt: Date,
  updatedAt: Date
}
```

#### 3. OTPs Collection

```javascript
{
  email: String,               // User's email
  otp: String,                 // Hashed OTP (not plaintext)
  attempts: Number,            // Failed attempts (max 3)
  expiresAt: Date,             // TTL index — auto-deleted after 5 min
  createdAt: Date
}
```

#### 4. AccessRequests Collection

```javascript
{
  doctorId: ObjectId,          // Doctor requesting access
  patientId: ObjectId,         // Patient being requested
  status: String,              // 'pending' | 'approved' | 'denied'
  message: String,             // Doctor's request message
  createdAt: Date,
  updatedAt: Date
}
// Compound unique index on (doctorId, patientId) prevents duplicates
```

#### 5. AuditLogs Collection

```javascript
{
  userId: ObjectId,            // Who performed the action
  recordId: ObjectId,          // Which record was affected
  action: String,              // 'CREATE' | 'VIEW' | 'UPDATE' | 'DELETE' | 'SHARE'
  dataHash: String,            // SHA-256 hash of record data
  transactionHash: String,     // Blockchain transaction ID
  metadata: Object,            // Additional context
  createdAt: Date
}
```

#### 6. ShareTokens Collection

```javascript
{
  token: String,               // 256-bit cryptographically random token
  patientId: ObjectId,         // Patient whose records are shared
  expiresAt: Date,             // TTL index — auto-purged after expiry
  accessCount: Number,         // How many times accessed
  createdAt: Date
}
```

### Key Database Features

- **TTL Indexes** — OTPs and ShareTokens are automatically deleted by MongoDB after expiry
- **Compound Unique Index** — On AccessRequests `(doctorId + patientId)` to prevent duplicate requests
- **AES-256 Encryption at Rest** — MongoDB Atlas encrypts all data on disk
- **Mongoose ODM** — Provides schema validation, type casting, and pre-save hooks
- **bcrypt Pre-Save Hook** — Password is automatically hashed before saving to the database

---

## 10. File Storage — Cloudflare R2

### How File Uploads Work

```
1. Frontend → POST /api/upload/presign → Backend generates presigned upload URL
2. Frontend → PUT to presigned URL → File uploaded directly to R2 (bypasses backend)
3. Frontend → POST /api/upload/confirm → Backend saves file metadata in MongoDB
4. When viewing → Backend generates presigned download URL (5-minute expiry)
```

### Why Cloudflare R2?

| Feature | Cloudflare R2 | AWS S3 |
|---------|---------------|--------|
| **Egress Fees** | $0 (zero) | $0.09/GB |
| **S3 Compatible** | Yes | Yes (native) |
| **Global CDN** | Included | Extra cost |
| **Storage Cost** | $0.015/GB/month | $0.023/GB/month |
| **Free Tier** | 10 GB | 5 GB (12 months only) |

### File Storage Details

- Files are stored with unique keys: `userId/timestamp_filename`
- Supported formats: PDF, JPEG, PNG
- Maximum file size: 10 MB
- Upload via **multer** middleware (in-memory buffer, no disk storage)
- Presigned URLs expire in **5 minutes** for security
- Patient profile photos are stored with a **public proxy URL** for NFC card access

---

## 11. Security Mechanisms — In Detail

### 11.1 JWT Authentication

**What is JWT?** — JSON Web Token is a compact, URL-safe means of representing claims securely between two parties.

**How it works in MediLocker:**

```
User Login → Server validates credentials
           → Server creates JWT signed with HMAC-SHA256
           → Server returns: { accessToken (15 min), refreshToken (7 days) }
           
Subsequent Requests → Client sends: Authorization: Bearer <accessToken>
                    → Server verifies HMAC-SHA256 signature
                    → Extracts userId and role from token payload
                    → Grants or denies access
```

**JWT Payload structure:**
```json
{
  "userId": "507f1f77bcf86cd799439011",
  "role": "patient",
  "iat": 1680000000,     
  "exp": 1680000900       
}
```

**Why JWT over sessions?**
- **Stateless** — No server-side session storage needed
- **Horizontally scalable** — Any server can verify the token
- **Cross-platform** — Same token works for web and mobile

### 11.2 OTP Email Verification

```
User Registers → System generates 6-digit random OTP (100000–999999)
              → All previous OTPs for this email are invalidated
              → OTP is saved with 5-minute TTL in MongoDB
              → OTP is sent via email (Nodemailer + Gmail SMTP)
              
User Verifies → System checks: (a) code matches, (b) not expired, (c) attempts < 3
             → If pass: account activated, JWT tokens issued
             → If fail: attempts counter incremented
             → After 3 fails: OTP force-expired, new one required
```

### 11.3 Password Hashing (bcrypt)

```
Registration → password = "SecurePass@123"
            → salt = crypto.random(10 rounds)
            → hash = bcrypt(password + salt)     // ~100ms computation
            → DB stores: { password: "$2a$10$..." }  // Only the hash

Login → entered = "SecurePass@123"
     → bcrypt.compare(entered, storedHash) → true/false
     → Original password NEVER recoverable from hash
```

**Password Requirements:**
- Minimum 8 characters
- At least 1 uppercase letter
- At least 1 lowercase letter
- At least 1 number
- At least 1 special character (@, #, $, etc.)

### 11.4 Role-Based Access Control (RBAC)

| Role | Can Create Records | Can View Records | Can Approve Access | Can Manage Users |
|------|-------------------|-----------------|-------------------|-----------------|
| **Patient** | Own records | Own records | Yes (approve/deny) | No |
| **Doctor** | For patients | Shared/approved | No (requests only) | No |
| **Lab Assistant** | Upload test results | Own uploads | No | No |
| **Admin** | Full access | Full access | Full access | Yes |

**Implementation:** Every protected API endpoint has role middleware:
```javascript
router.post('/create', authenticate, authorize('doctor', 'labassistant', 'patient'), createRecord);
```

### 11.5 Additional Security Measures

| Measure | Implementation | Protection Against |
|---------|---------------|-------------------|
| Rate Limiting | 100 req/15 min per IP | DDoS, brute-force |
| Login Rate Limit | 5 attempts/15 min | Password guessing |
| CORS Whitelisting | Only allowed origins | Cross-origin attacks |
| Helmet.js | Security HTTP headers | XSS, clickjacking, MIME sniffing |
| Mongoose ODM | Parameterized queries | NoSQL injection |
| React (auto-escape) | JSX escapes output | XSS attacks |
| CSRF mitigation | Token-based auth | Cross-site request forgery |
| HTTPS/TLS | All traffic encrypted | Man-in-the-middle |
| AES-256 at rest | MongoDB Atlas encryption | Physical data theft |

---

## 12. Blockchain Integration — Hyperledger Fabric

### Why Hyperledger Fabric (Not Ethereum/Bitcoin)?

| Feature | Hyperledger Fabric | Ethereum |
|---------|-------------------|----------|
| **Type** | Private/Permissioned | Public |
| **Consensus** | Raft (fast) | Proof-of-Stake (slow) |
| **Transaction Cost** | $0 (free) | $0.50–$50 per tx |
| **Privacy** | Data stays within network | Data visible to everyone |
| **Speed** | ~2 seconds | 15–60 seconds |
| **Healthcare Suitable** | Yes (HIPAA-compliant) | No (data is public) |
| **Smart Contract Language** | Go, Java, Node.js | Solidity |

### How the Blockchain Audit Trail Works

```
Step 1: User performs action (create/view/update/delete/share a record)
        ↓
Step 2: Backend computes SHA-256 hash of the record data
        ↓
Step 3: Backend sends hash + metadata to Hyperledger Fabric via Docker/WSL
        ↓
Step 4: Chaincode (Go) validates and stores entry on immutable ledger
        ↓
Step 5: Transaction ID is returned and saved in MongoDB audit log
```

**Critical Point:** Only the **SHA-256 hash** is stored on the blockchain — **NEVER actual patient data**. This ensures:
- HIPAA compliance (no protected health information on blockchain)
- Privacy preservation
- Small on-chain storage footprint

### Chaincode Functions (Written in Go)

The chaincode `medical-audit` has these functions:

| Function | Purpose | Type |
|----------|---------|------|
| `InitLedger()` | Initializes audit count to 0 | Invoke |
| `LogAudit(recordId, action, userId, dataHash, metadata)` | Creates immutable audit entry | Invoke |
| `GetRecordAudits(recordId)` | Returns all audits for a record | Query |
| `VerifyIntegrity(recordId, currentHash)` | Compares current hash vs stored hash | Query |
| `GetAuditCount()` | Returns total number of audit entries | Query |
| `GenerateHash(data)` | Computes SHA-256 hash | Query |

### Integrity Verification Flow

```
User clicks "Verify Integrity" on a record
  ↓
Backend computes current SHA-256 hash of the record data
  ↓
Backend calls VerifyIntegrity() on blockchain with currentHash
  ↓
Chaincode compares currentHash with storedHash
  ↓
If match → ✅ "Record is verified — data has not been tampered with"
If mismatch → ❌ "ALERT: Record may have been tampered with!"
```

### Fabric Network Architecture

```
                    ┌─────────────────┐
                    │  Orderer Node   │
                    │   (Raft)        │
                    └────────┬────────┘
                             │
            ┌────────────────┼────────────────┐
            │                                  │
    ┌───────┴────────┐              ┌─────────┴──────────┐
    │  Peer 0 (Org1) │              │  Peer 0 (Org2)     │
    │  + Chaincode   │              │  + Chaincode        │
    │  medical-audit │              │  medical-audit      │
    └────────────────┘              └────────────────────┘
```

- **1 Orderer Node** — Raft consensus, orders transactions
- **2 Peer Nodes** — Execute chaincode, maintain ledger copies
- **Channel:** `ehrchannel`
- **Chaincode:** `medical-audit` (written in Go)

---

## 13. Solidity Smart Contract — Polygon (Alternative)

In addition to Hyperledger Fabric, MediLocker also includes a **Solidity smart contract** deployable on the **Polygon blockchain** (public).

### Contract: `MedicalAuditTrail.sol`

```solidity
contract MedicalAuditTrail {
    struct AuditEntry {
        string recordId;
        string action;
        address userAddress;
        string userId;
        bytes32 dataHash;
        uint256 timestamp;
        string metadata;
    }
    
    function logAudit(recordId, action, userId, dataHash, metadata) → returns auditIndex
    function getRecordAudits(recordId) → returns AuditEntry[]
    function verifyRecordIntegrity(recordId, currentHash) → returns (isValid, storedHash)
    function getAuditCount() → returns total count
}
```

### Why Both Blockchains?

| Aspect | Hyperledger Fabric | Polygon |
|--------|-------------------|---------|
| **Use Case** | Primary audit trail | Public verifiability option |
| **Cost** | $0/transaction | ~$0.01/transaction |
| **Visibility** | Organization-only | Anyone on PolygonScan |
| **Speed** | ~2 seconds | ~5 seconds |
| **Privacy** | Maximum | Less (public chain) |

---

## 14. NFC Smart Card Integration

### Hardware

- **Card:** LINQS® DESFire EV1 8K PVC NFC Card
- **Storage:** 8 KB (8,192 bytes)
- **Encryption:** AES-128
- **Standard:** ISO 14443-4, NFC Forum Type 4
- **Compatible Devices:** Any Android 8.0+ phone with NFC hardware

### How NFC Works in MediLocker

#### Writing Data (Doctor/Admin only):

```
1. Doctor selects patient and fills emergency data form
2. App fetches write key from backend API over HTTPS
3. Write key stored in memory only (never on disk)
4. Doctor taps NFC card on phone
5. App authenticates with card using AES-128 write key
6. Emergency data formatted as NDEF text record
7. Data written to card: name, age, blood group, allergies, 
   recent operations, emergency contacts, profile photo URL
8. Write key cleared from memory
9. Operation logged in audit trail
```

#### Reading Data (Anyone — NO app, NO internet needed):

```
1. Any NFC-enabled phone taps the card
2. Phone reads NDEF text record directly from card
3. Emergency medical information displayed immediately
4. No app installation required
5. No internet connection required
6. No authentication required
7. Works in airplane mode
```

#### NDEF Message Format (What gets stored on the card):

```
🚨 EMERGENCY MEDICAL INFO 🚨
━━━━━━━━━━━━━━━━━━━━━━━━━━━
Name: Jeevan Patil
Age: 22 years
Blood Group: O+
━━━━━━━━━━━━━━━━━━━━━━━━━━━
⚠️ ALLERGIES: Penicillin, Ibuprofen
━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 Recent Operation: Appendectomy (2025)
━━━━━━━━━━━━━━━━━━━━━━━━━━━
📞 Emergency Contact:
Ramesh Patil
+91 98765 43210
━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### Role-Based NFC Permissions

| Feature | Patient | Doctor | Admin |
|---------|---------|--------|-------|
| Read emergency data | ✅ | ✅ | ✅ |
| Write/update card | ❌ | ✅ | ✅ |
| Initialize new card | ❌ | ❌ | ✅ |
| Reset/format card | ❌ | ❌ | ✅ |
| View card info | Own card | Assigned patients | All cards |

### NFC Security

- Write keys **never hardcoded** in the app — always fetched from backend over HTTPS
- Keys stored **in memory only** — cleared after use and on logout
- Card chip secured with **AES-128 encryption** — prevents cloning or unauthorized memory extraction
- All write operations **logged on blockchain** for accountability
- Emergency **read access requires no authentication** — this is intentional for life-saving scenarios

---

## 15. Key Features — Functional Walkthrough

### 15.1 User Registration Flow

```
1. User fills registration form (name, email, password, role)
2. Password validated against strength requirements
3. Backend sends 6-digit OTP to email
4. User enters OTP within 5 minutes (max 3 attempts)
5. Account activated → JWT tokens issued → Redirected to dashboard
```

### 15.2 Access Request Workflow

```
1. Doctor searches for patient by email
2. Doctor sends access request with optional message
3. Patient receives email notification
4. Patient sees request in dashboard with approve/deny buttons
5. Patient approves → Doctor gets read access to ALL patient records
6. System prevents duplicate requests (compound unique index)
7. Both parties notified by email at each step
```

### 15.3 QR Code–Based Temporary Sharing

```
1. Patient opens a record they want to share
2. Clicks "Share via QR" → System generates a cryptographic token
   - Token: 32-byte (256-bit) CSPRNG random → URL-safe Base64
   - Configurable expiry: 4 hours, 24 hours, or 7 days
3. QR code rendered on screen
4. Anyone scans QR → Opens URL → Views record WITHOUT login
5. After expiry, token is auto-purged from database
6. Every QR access is logged (accessor identity + timestamp)
```

### 15.4 Medical Record Management

```
Create: Doctor/patient fills form (title, description, type, files)
        → File uploaded to R2 → Metadata saved in MongoDB
        → SHA-256 hash logged on blockchain

View:   Click record → Presigned URL generated for files (5-min expiry)
        → Blockchain audit badge shows verification status

Update: Only creator can edit → New hash logged on blockchain

Delete: Creator or admin → Record marked deleted → Blockchain entry created

Share:  Patient can share with specific users or via QR code
```

### 15.5 Admin Dashboard

```
- View all users with filters (role, status, search)
- Activate/deactivate user accounts
- View system statistics (total users, records, audits)
- Monitor blockchain audit trail
- Cannot deactivate own account (safety check)
```

### 15.6 Email Notification System

The system sends emails for:
- OTP during registration
- Access request received (to patient)
- Access request approved/denied (to doctor)
- Record shared with you
- Record created for you

---

## 16. Algorithms Used

### Algorithm 1: NFC Card Data Retrieval Flow

1. User taps NFC card on mobile device
2. Device reads NDEF payload (hidden routing link)
3. Card chip secured with **AES-128** encryption (prevents cloning)
4. Device requests data from backend over **HTTPS/TLS**
5. Server sends public details instantly (name, photo) and encrypted emergency details after AES-256 decryption

### Algorithm 2: Blockchain Audit Trail & Integrity Verification

1. Action triggers capture of: User ID, Action Type, Record ID, Timestamp
2. System computes **SHA-256 hash** of record data (256-bit fingerprint)
3. Hash + metadata submitted to Hyperledger Fabric chaincode
4. Chaincode validates and permanently records on immutable ledger
5. **Tampering detection:** Re-compute hash → compare with blockchain hash → mismatch = tampering

### Algorithm 3: Password Hashing & Authentication

1. Registration: Generate random salt → bcrypt with work factor 10 → store hash
2. Login: bcrypt.compare(entered, storedHash) → true/false
3. Success: Issue JWT signed with **HMAC-SHA256** (access: 15 min, refresh: 7 days)
4. Subsequent requests: Server re-verifies HMAC-SHA256 signature → grant/deny

### Algorithm 4: OTP Verification

1. Generate 6-digit random code (PRNG, range 100000–999999)
2. Invalidate all previous OTPs for this email
3. Save with **5-minute TTL** in MongoDB
4. Deliver via encrypted SMTP
5. Verify: code match + not expired + attempts < 3

### Algorithm 5: Cryptographic Token Generation (QR Sharing)

1. Generate 32-byte token using **CSPRNG** (`crypto.randomBytes(32)`)
2. Encode as URL-safe Base64, store with expiry (4h / 24h / 7d)
3. Embed in shareable URL → render as QR code
4. Access: validate token existence + expiry → expired tokens auto-purged (TTL index)
5. All access events logged

### Algorithm 6: Role-Based Access Control (RBAC)

1. User assigned role at registration: Patient/Doctor/Lab Assistant/Admin
2. Every API request: JWT verified → role extracted from token
3. Authorization middleware: check if role ∈ allowed roles for this endpoint
4. If authorized → proceed; if not → 403 "Access Denied"
5. Runs on **every single protected endpoint** — even crafted API requests are blocked

---

## 17. API Design

### 30+ RESTful Endpoints in 6 Modules

#### Authentication Module (`/api/auth`)

| Method | Endpoint | Purpose | Auth Required |
|--------|----------|---------|---------------|
| POST | `/register` | Register new user | No |
| POST | `/verify-otp` | Verify email OTP | No |
| POST | `/resend-otp` | Resend OTP | No |
| POST | `/login` | Login | No |
| POST | `/refresh` | Refresh access token | No |
| GET | `/profile` | Get current user profile | Yes |
| PUT | `/profile` | Update profile | Yes |
| PUT | `/change-password` | Change password | Yes |

#### Medical Records Module (`/api/records`)

| Method | Endpoint | Purpose | Auth Required |
|--------|----------|---------|---------------|
| POST | `/` | Create record | Yes |
| GET | `/:patientId` | Get patient's records | Yes |
| GET | `/view/:recordId` | View single record | Yes |
| GET | `/my-records` | Get own records | Yes |
| PUT | `/:recordId` | Update record | Yes |
| DELETE | `/:recordId` | Delete record | Yes |
| POST | `/:recordId/share` | Share with users | Yes |
| DELETE | `/:recordId/share/:userId` | Revoke sharing | Yes |
| GET | `/shared-with-me` | Get shared records | Yes |
| POST | `/:recordId/files` | Add file to record | Yes |
| GET | `/shared/all/:token` | View via share token | **No** |

#### Access Requests Module (`/api/access-requests`)

| Method | Endpoint | Purpose | Auth Required |
|--------|----------|---------|---------------|
| POST | `/` | Create access request | Yes (Doctor) |
| GET | `/received` | Get received requests | Yes (Patient) |
| GET | `/sent` | Get sent requests | Yes (Doctor) |
| PUT | `/:requestId/approve` | Approve request | Yes (Patient) |
| PUT | `/:requestId/deny` | Deny request | Yes (Patient) |
| DELETE | `/:requestId` | Cancel request | Yes (Doctor) |

#### Upload Module (`/api/upload`)

| Method | Endpoint | Purpose | Auth Required |
|--------|----------|---------|---------------|
| POST | `/presign` | Get presigned upload URL | Yes |
| POST | `/confirm` | Confirm upload completion | Yes |

#### Blockchain Module (`/api/blockchain`)

| Method | Endpoint | Purpose | Auth Required |
|--------|----------|---------|---------------|
| GET | `/audit/:recordId` | Get audit trail | Yes |
| GET | `/verify/:recordId` | Verify integrity | Yes |
| GET | `/stats` | Get blockchain stats | Yes |

#### Admin Module (`/api/admin`)

| Method | Endpoint | Purpose | Auth Required |
|--------|----------|---------|---------------|
| GET | `/users` | List all users (filtered) | Yes (Admin) |
| PUT | `/users/:userId/status` | Activate/deactivate user | Yes (Admin) |
| GET | `/stats` | System statistics | Yes (Admin) |

### Consistent Response Format

Every API response follows this structure:

```json
// Success
{
  "success": true,
  "message": "Record created successfully",
  "data": { /* response payload */ }
}

// Error
{
  "success": false,
  "message": "Validation failed",
  "errors": [ /* detailed error list */ ]
}
```

---

## 18. Deployment Architecture

```
┌──────────────┐         ┌──────────────┐         ┌──────────────────┐
│   Vercel      │         │   Render      │         │  MongoDB Atlas    │
│  (Frontend)   │ ──API──▶│  (Backend)    │ ──DB───▶│  (Database)       │
│  React + Vite │         │ Node.js+Express│        │  Free/Shared Tier │
│  Edge CDN     │         │  Free Tier    │         │  512 MB           │
└──────────────┘         └──────┬───────┘         └──────────────────┘
                                │
                    ┌───────────┼───────────┐
                    │                       │
            ┌───────┴────────┐     ┌───────┴────────┐
            │ Cloudflare R2   │     │ Hyperledger    │
            │ (File Storage)  │     │ Fabric (WSL)   │
            │ Zero egress fees│     │ Docker containers│
            └────────────────┘     └────────────────┘
```

### Cost Breakdown

| Service | Free Tier | Paid Tier |
|---------|-----------|-----------|
| **Vercel** (Frontend) | Unlimited deploys, 100 GB bandwidth | — |
| **Render** (Backend) | 750 hours/month, auto-sleep | $7/month always-on |
| **MongoDB Atlas** | 512 MB, shared cluster | $57/month dedicated |
| **Cloudflare R2** | 10 GB storage, 10M reads | $0.015/GB/month |
| **Hyperledger Fabric** | Self-hosted (WSL/Docker) | $0 |
| **TOTAL** | **$0/month** | **$64–$200/month** |

Compare: **Epic EHR** costs **$500,000–$10,000,000** to deploy.

---

## 19. Results & Performance Metrics

### API Response Times

| Operation | Average Time |
|-----------|-------------|
| Record listing (paginated) | **245 ms** |
| Single record retrieval | **180 ms** |
| Record creation with file upload | **1,250 ms** |
| User login | **320 ms** |
| Registration (with OTP email) | **850 ms** |
| Access request approval | **290 ms** |
| File upload (1 MB to R2) | **780 ms** |
| Presigned URL generation | **25 ms** |
| Database query (indexed field) | **8–15 ms** |

### Security Test Results — All Passed ✅

| Test | Result |
|------|--------|
| Expired/invalid JWT tokens rejected | ✅ Pass |
| Unauthorized record access blocked | ✅ Pass |
| Role enforcement on all routes | ✅ Pass |
| Weak passwords rejected | ✅ Pass |
| OTP reuse prevented | ✅ Pass |
| File size > 10 MB rejected | ✅ Pass |
| NoSQL injection attempts blocked | ✅ Pass |
| XSS attempts escaped | ✅ Pass |
| Rate limiting enforced | ✅ Pass |
| Blockchain integrity verification | ✅ Pass |

---

## 20. Comparison with Existing Systems

| Feature | MediLocker | Epic MyChart | OpenMRS |
|---------|-----------|-------------|---------|
| **Deployment** | Cloud (PaaS) | On-premise/Cloud | Self-hosted |
| **Monthly Cost** | $0–$200 | $1,000+ | Free (hosting extra) |
| **Patient Access Control** | ✅ Granular (approve/deny) | ❌ Limited | ⚠️ Basic |
| **QR Sharing** | ✅ Yes (time-limited) | ❌ No | ❌ No |
| **Access Requests** | ✅ Bidirectional | ❌ No | ❌ No |
| **Blockchain Audit** | ✅ Yes (Fabric) | ❌ No | ❌ No |
| **NFC Emergency Access** | ✅ Yes (offline) | ❌ No | ❌ No |
| **Setup Time** | 1 hour | Weeks–Months | Days |
| **Mobile App** | ✅ Android | ✅ iOS+Android | ⚠️ Third-party |
| **Adaptive NFC Display** | ✅ 3 modes | ❌ No | ❌ No |

---

## 21. Conclusion & Future Scope

### Conclusion

MediLocker successfully demonstrates a **revolutionary approach** to healthcare data management by:

1. **Bridging physical and digital** — NFC smart cards provide instant offline emergency access
2. **Patient empowerment** — Patients fully control who sees their data through a bidirectional access workflow
3. **Tamper-proof security** — Hyperledger Fabric blockchain ensures every action is permanently and immutably recorded
4. **Emergency life-saving** — First responders can access vital medical data with a simple card tap — no app, no internet, no password
5. **Cost accessibility** — $0–$200/month vs. $500K+ for commercial alternatives, making it accessible to small clinics and rural health centers

### Future Scope

1. **HL7 FHIR Standard APIs** — Interoperability with other healthcare systems
2. **Multi-Factor Authentication** — Authenticator app + biometric verification
3. **AI-Powered Analytics** — Predictive health insights, anomaly detection in access patterns
4. **Telemedicine Integration** — Video consultations within patient records
5. **iOS App** — Swift/SwiftUI native application
6. **DICOM Support** — Medical imaging formats (X-ray, CT, MRI) with web viewer
7. **Offline PWA** — Progressive web app mode for low-connectivity areas
8. **Multi-Language Support** — Internationalization for global deployment

---

## 22. Potential Q&A (Questions & Answers)

### ❓ Architecture & Design Questions

---

**Q1: Why did you choose a three-tier architecture?**

**Answer:** We chose a three-tier architecture (Presentation → Application Logic → Data) for several reasons:
- **Separation of concerns** — Each layer has a single responsibility, making the code modular and maintainable.
- **Independent scaling** — The frontend (Vercel) can scale separately from the backend (Render) and database (Atlas).
- **Technology flexibility** — We can replace the frontend framework (say, from React to Angular) without touching the backend.
- **Security** — The database is never directly accessible from the client; all access goes through the API layer with authentication and authorization.

---

**Q2: Why MongoDB (NoSQL) instead of MySQL or PostgreSQL (SQL)?**

**Answer:** We chose MongoDB for several reasons:
- **Flexible schema** — Medical records have varying fields (prescriptions have dosage, lab tests have values, scans have image files). MongoDB's document model handles this naturally without ALTER TABLE operations.
- **JSON-native** — Our API communicates in JSON, and MongoDB stores JSON documents, eliminating the need for ORM translation overhead.
- **MongoDB Atlas** — Provides a free tier with managed cloud hosting, automatic backups, AES-256 encryption at rest, and auto-scaling.
- **TTL Indexes** — MongoDB natively supports document expiration, which we use for OTPs (5-minute expiry) and share tokens (auto-purge after expiry).
- **Mongoose ODM** — Gives us schema validation, type casting, and middleware hooks (like auto-hashing passwords before save).

That said, for a production hospital system at scale, a relational database with ACID transactions might be preferred for strict data consistency. For our project scope, MongoDB is the optimal choice.

---

**Q3: Why React.js for the frontend?**

**Answer:** React was chosen because:
- **Component-based architecture** — Each UI element (buttons, modals, forms) is a reusable component, reducing code duplication.
- **Virtual DOM** — Only changed elements are re-rendered, making the UI fast and responsive.
- **Rich ecosystem** — Libraries like React Router (routing), Lucide React (icons), qrcode.react (QR generation) are readily available.
- **Industry standard** — React is used by Facebook, Instagram, Netflix, and Airbnb — extensive community and documentation.
- **Built-in XSS protection** — React automatically escapes JSX output, preventing cross-site scripting attacks.

---

**Q4: Why Node.js for the backend instead of Django, Spring Boot, or PHP?**

**Answer:** Node.js was selected because:
- **JavaScript everywhere** — Same language for frontend (React) and backend (Node.js), reducing context switching.
- **Non-blocking I/O** — Node.js handles concurrent API requests efficiently with its event loop, ideal for a web service with many simultaneous users.
- **npm ecosystem** — Largest package registry in the world. Libraries like Express.js, jsonwebtoken, bcryptjs, nodemailer, and AWS SDK are all available and well-maintained.
- **Lightweight** — Express.js is minimalist, giving us full control over middleware, routes, and error handling.
- **Deployment friendly** — Platforms like Render deploy Node.js apps with zero configuration.

---

### ❓ Security Questions

---

**Q5: How do you prevent SQL injection? (or NoSQL injection in your case?)**

**Answer:** Since we use MongoDB, SQL injection doesn't apply, but **NoSQL injection** is a real concern. We prevent it through:
1. **Mongoose ODM** — All database queries go through Mongoose, which handles parameterized queries and type casting. If someone passes `{ "$gt": "" }` as a password, Mongoose casts it as a string, not a query operator.
2. **express-validator** — All request body inputs are validated server-side. For example, email must match an email regex, role must be one of our four valid roles.
3. **Input sanitization** — We validate types and lengths before processing.
4. **No raw MongoDB queries** — We never use `collection.find()` with raw user input; all queries go through Mongoose methods.

---

**Q6: What happens if someone steals the JWT token?**

**Answer:** We mitigate this risk through multiple layers:
1. **Short-lived access tokens** — Access tokens expire in **15 minutes**, limiting the damage window.
2. **Refresh token rotation** — Refresh tokens expire in 7 days. When a new access token is issued, a new refresh token can be issued too.
3. **HTTPS only** — Tokens are transmitted exclusively over encrypted connections, preventing interception.
4. **Role-based authorization** — Even with a stolen token, the user can only perform actions their role allows. A stolen patient token can't access admin functions.
5. **Rate limiting** — Suspicious rapid requests from a single IP are blocked.
6. **Logout invalidation** — When a user logs out, the frontend clears tokens from localStorage.

In a production system, we could add token blacklisting, IP-based session binding, or sliding session windows for additional security.

---

**Q7: How is the password stored? Can you retrieve the original password?**

**Answer:** No, the original password is **never retrievable**. We use **bcrypt** hashing:
- When a user registers, bcrypt generates a random **salt** and hashes the password with **10 rounds** of computation (~100ms).
- The result is a one-way hash like `$2a$10$N9qo8uLOickgx2ZMR...` — it's computationally infeasible to reverse.
- During login, bcrypt takes the entered password, applies the same salt and rounds, and compares the output with the stored hash.
- Even if the database is breached, attackers only get hashed passwords. With bcrypt's cost factor of 10, it would take **years** to crack a single strong password via brute force.
- We also enforce strong password policies (8+ chars, uppercase, lowercase, digit, special character) to resist dictionary attacks.

---

**Q8: Why did you use OTP email verification instead of just a confirmation link?**

**Answer:** OTP verification was chosen because:
1. **Better security** — A 6-digit code expires in 5 minutes and allows only 3 attempts, making brute-force impractical (chance = 1 in 1,000,000 × 3 attempts × 5-minute window).
2. **No clickable links** — Email confirmation links can be phished or intercepted. OTPs require the user to manually enter the code, confirming they have access to the email.
3. **Rate-limited** — OTP resend is rate-limited to 5 requests per 15 minutes.
4. **Consistency with mobile** — The same flow works for our Android app where deep links (confirmation URLs) don't work well.
5. **TTL auto-cleanup** — MongoDB TTL indexes automatically purge expired OTPs, so no cleanup job is needed.

---

### ❓ Blockchain Questions

---

**Q9: Why Hyperledger Fabric and not Ethereum?**

**Answer:** This is a critical design decision. We chose Hyperledger Fabric because:

| Criteria | Hyperledger Fabric | Ethereum |
|----------|-------------------|----------|
| **Privacy** | Private/permissioned — only authorized orgs see data | Public — everyone sees everything |
| **Cost** | $0 per transaction | Gas fees ($0.50–$50 per tx) |
| **Speed** | ~2 seconds | 15–60 seconds |
| **Healthcare compliance** | HIPAA-friendly (data stays private) | Not HIPAA-friendly (public visibility) |
| **Control** | We control the network participants | No control over validators |

For healthcare applications dealing with sensitive patient data, a **permissioned blockchain** is the appropriate choice. Even though we only store hashes (not actual data), the metadata pattern of transactions on a public chain could still reveal sensitive operational information.

---

**Q10: If you're only storing hashes on the blockchain, why not just use a regular database?**

**Answer:** Excellent question. The key difference is **immutability and trust**:
1. **A database can be altered** — An admin or attacker with database access can modify records and update timestamps to cover their tracks. There's no way to detect this.
2. **A blockchain cannot be altered** — Once a hash is written, it is permanently recorded across distributed nodes. Altering it would require consensus from the majority of peers, which is computationally infeasible.
3. **Integrity verification** — We compute the hash of the current data and compare it with the hash stored on the blockchain. If even a single character was changed in the database, the hashes won't match, and tampering is immediately detected.
4. **Legal evidence** — In case of disputes, the blockchain audit trail provides **legally defensible** proof of who accessed what and when, since the entries are tamper-proof.
5. **Zero trust model** — Even the system administrator cannot silently modify records. This is crucial for patient trust and regulatory compliance.

---

**Q11: What is SHA-256 and why do you use it?**

**Answer:** SHA-256 (Secure Hash Algorithm, 256-bit) is a cryptographic hash function that:
- Takes any input (text, file, data) and produces a fixed **256-bit (64 character hex)** output.
- Is **deterministic** — the same input always produces the same hash.
- Is **one-way** — you cannot reverse the hash to get the original data.
- Is **collision-resistant** — it's practically impossible to find two different inputs that produce the same hash.

We use it to create a "digital fingerprint" of each medical record. This fingerprint is stored on the blockchain. To verify integrity, we re-compute the fingerprint and compare it with the stored one. If they match, the record hasn't been tampered with.

Example:
```
Input: "Patient: John, Diagnosis: Flu, Date: 2026-04-11"
SHA-256: 0x3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b
```
Change even one character and the hash changes completely.

---

**Q12: How does the chaincode work on Hyperledger Fabric?**

**Answer:** Our chaincode is written in **Go** and deployed on the Fabric network. Here's how it works:
1. **Deployment** — The chaincode (`medical-audit`) is installed on peer nodes and committed to the `ehrchannel` channel.
2. **Invocation** — When the backend needs to log an audit, it executes a `peer chaincode invoke` command via Docker in WSL, passing the function name and arguments.
3. **LogAudit** function receives: recordId, action, userId, dataHash, metadata → creates a composite key `audit~recordId~txID` → stores the entry on the ledger → increments audit count.
4. **GetRecordAudits** uses partial composite key queries to retrieve all entries for a specific record.
5. **VerifyIntegrity** compares the current hash with the stored hash and returns whether they match.
6. **Raft consensus** — The orderer node ensures all peers agree on the order of transactions before committing.

---

### ❓ NFC Questions

---

**Q13: What happens if the NFC card is lost or stolen?**

**Answer:** We designed for this scenario:
1. **Limited data exposure** — The card only contains **emergency medical information** (name, blood group, allergies, emergency contact). It does NOT contain passwords, financial data, or full medical history.
2. **Information is already semi-public** — The data on the card is the same information a patient would share with a first responder in an emergency — it's meant to be publicly readable.
3. **No authentication data** — The card doesn't store JWT tokens, passwords, or any credentials that could be used to access the full system.
4. **Admin can reset** — If a card is lost, an admin can deregister the old card and initialize a new one.
5. **Write-protected** — Without the AES-128 write key (which is never stored on the card or the phone), the data cannot be modified by a thief.

---

**Q14: Why can any phone read the card? Isn't that a security risk?**

**Answer:** This is a **deliberate design decision**, not a flaw:
- In an emergency (car accident, cardiac arrest, anaphylaxis), the patient is **unconscious**. They cannot unlock their phone, open an app, or provide a password.
- The **first responder** might be a stranger, a paramedic, or a bystander with no prior relationship to the patient.
- The information needs to be **instantly accessible** to save the patient's life.
- The data on the card is limited to what would be on a traditional medical alert bracelet — just in a digital, more comprehensive format.
- The trade-off between emergency accessibility and data restriction was a conscious design choice favoring **patient safety**.

---

**Q15: What is the DESFire EV1 chip? Why this specific card?**

**Answer:** DESFire EV1 8K is a high-security NFC chip by NXP Semiconductors:
- **8 KB storage** — Enough for emergency data, patient ID, and profile photo URL.
- **AES-128 encryption** — Hardware-level encryption for authentication and data protection.
- **Multiple application support** — Can store different types of data in separate "applications" with independent access keys.
- **ISO 14443-4 compliant** — Works with standard NFC readers worldwide.
- **NFC Forum Type 4** — Supports NDEF format, which is readable by any NFC phone without requiring a specific app.
- **Widely used** — Used in transit cards (Delhi Metro, London Oyster), access control, and payment systems.

---

### ❓ Feature & Workflow Questions

---

**Q16: How does the access request workflow ensure patient privacy?**

**Answer:** The workflow is designed to give patients **complete control**:
1. Doctors cannot view any patient records without explicit approval.
2. The system sends email notifications to patients when a request is received.
3. Patients can see the doctor's name, email, and message before deciding.
4. Patients can **deny** without any consequence.
5. Even after approval, the doctor gets **read-only** access — they cannot delete or modify existing records.
6. A compound unique index on `(doctorId, patientId)` prevents a doctor from spamming requests.
7. Every access approval or denial is logged on the blockchain for accountability.

---

**Q17: What happens when a QR code expires?**

**Answer:** When the configured time period (4h/24h/7d) passes:
1. MongoDB's **TTL index** automatically deletes the ShareToken document from the database.
2. If someone scans the QR code after expiry, the system checks for the token, finds it doesn't exist, and returns a "Token expired or invalid" error.
3. The QR code becomes permanently useless — it cannot be reactivated.
4. All accesses that occurred while the token was valid are still logged in the audit trail.

---

**Q18: Can a patient upload their own records?**

**Answer:** Yes! The system supports **patient self-upload**:
1. Patients can create records from their dashboard
2. They can attach files (PDF, JPEG, PNG up to 10 MB) via a drag-and-drop interface
3. Files are uploaded to Cloudflare R2 via presigned URLs
4. The record creation triggers a blockchain audit entry
5. This addresses scenarios where patients have records from other hospitals they want to consolidate

---

**Q19: How do you handle concurrent access?**

**Answer:** We handle concurrency through:
1. **Stateless JWT** — Each request carries its own authentication context, so there's no shared session state.
2. **MongoDB's built-in concurrency control** — Mongoose operations are atomic at the document level.
3. **Presigned URLs** — Each file access gets its own temporary URL, avoiding contention.
4. **Rate limiting** — Prevents any single user from overwhelming the system.
5. Our performance testing shows the system handles **50+ concurrent users** without degradation.

---

### ❓ Deployment & Cost Questions

---

**Q20: How can this system cost $0/month when enterprise EHRs cost millions?**

**Answer:** The cost difference comes from:
1. **Free tiers** — Vercel (frontend), Render (backend), MongoDB Atlas (512 MB), Cloudflare R2 (10 GB) all offer generous free tiers.
2. **No licensing fees** — We use entirely open-source software (Node.js, React, MongoDB, Hyperledger Fabric).
3. **No on-premise hardware** — Everything runs on cloud infrastructure. No servers to buy, cool, or maintain.
4. **Self-hosted blockchain** — Hyperledger Fabric runs in Docker containers on any Linux machine (or WSL on Windows), costing $0.
5. **Enterprise EHRs include** — Custom development, on-site installation, training, support contracts, licensing fees, dedicated hardware, and compliance consulting — none of which apply to a cloud-native project.

For a real-world hospital deployment, costs would increase to $50–$200/month for dedicated database and compute resources, but that's still **2,500x cheaper** than alternatives.

---

**Q21: Is this system HIPAA compliant?**

**Answer:** MediLocker incorporates several HIPAA-aligned security controls:
- **Encryption at rest** (AES-256 via MongoDB Atlas)
- **Encryption in transit** (HTTPS/TLS)
- **Access control** (RBAC + patient consent)
- **Audit trail** (blockchain-backed, immutable)
- **Data integrity** (SHA-256 hash verification)
- **Minimum necessary standard** — Only hashes on blockchain, never PHI

For full HIPAA compliance in a production environment, additional steps would be needed: Business Associate Agreements (BAAs) with cloud providers, regular security audits, data backup policies, breach notification procedures, and employee training. Our project demonstrates the technical foundation for HIPAA compliance.

---

### ❓ Technical Deep-Dive Questions

---

**Q22: Explain how JWT tokens are generated and verified in your system.**

**Answer:**
**Generation (on login):**
```
1. User submits email + password
2. Server validates credentials via bcrypt.compare()
3. If valid, server creates payload: { userId: "...", role: "patient" }
4. Server signs payload with JWT_SECRET using HMAC-SHA256 algorithm
5. Result: header.payload.signature (Base64-encoded)
6. Access token (15 min expiry) + Refresh token (7 days) returned
```

**Verification (on each request):**
```
1. Client sends: Authorization: Bearer <token>
2. Server extracts token from header
3. Server re-computes HMAC-SHA256 signature using JWT_SECRET
4. Compares computed signature with token's signature
5. If match → token is authentic; extract userId and role
6. If mismatch → token was tampered with → 401 Unauthorized
7. Check expiration: if current time > exp → token expired → 401
```

---

**Q23: What is Raft consensus and how does it work in your blockchain?**

**Answer:** Raft is the consensus mechanism used by Hyperledger Fabric's ordering service:
1. **Leader Election** — One orderer node is elected as leader. It receives all transaction proposals.
2. **Log Replication** — The leader appends transactions to its log and replicates them to follower nodes.
3. **Commitment** — Once a majority of nodes acknowledge receipt, the transaction is committed.
4. **Fault Tolerance** — Raft can tolerate (n-1)/2 node failures. With 3 nodes, it survives 1 failure.

Compared to Proof-of-Work (Bitcoin) or Proof-of-Stake (Ethereum), Raft is:
- **Much faster** (~2 seconds vs 15–60 seconds)
- **Energy efficient** (no mining)
- **Deterministic** (no probabilistic finality)
- **Suitable for permissioned networks** (our use case)

---

**Q24: How does multer handle file uploads? Why in-memory instead of disk?**

**Answer:** Multer is our file upload middleware for Express.js:
1. **In-memory storage** — Files are buffered in server RAM, not saved to disk. This is done because:
   - Our deployment (Render) provides ephemeral storage — files saved to disk would be lost on restart.
   - In-memory processing is faster — no disk I/O overhead.
   - Files go directly from memory to Cloudflare R2 — the server is just a pass-through.
2. **Validation** — Multer checks file type (PDF, JPEG, PNG only) and size (max 10 MB) before accepting.
3. **Unique key generation** — Files are stored in R2 with the key `userId/timestamp_filename` to avoid collisions.
4. **Presigned URLs** — After upload, the file is accessed only via time-limited presigned URLs (5-minute expiry), never through direct R2 links.

---

**Q25: What would you change if you had to rebuild this project from scratch?**

**Answer:** Great question for self-reflection:
1. **TypeScript** instead of JavaScript — For better type safety, fewer runtime errors, and improved developer experience.
2. **Redis cache** — For session management, rate limiting state, and caching frequently accessed data instead of relying solely on MongoDB.
3. **WebSocket notifications** — Real-time push notifications instead of polling for access request updates.
4. **Microservices** — Split auth, records, blockchain, and file services into separate deployable units for better scaling.
5. **Kubernetes** — For orchestrating the Hyperledger Fabric network instead of manual Docker/WSL setup.
6. **FHIR compliance from day one** — HL7 FHIR standard APIs for healthcare interoperability.
7. **iOS app** — A native iOS companion using Swift/SwiftUI alongside the Android app.

---

### ❓ General / Conceptual Questions

---

**Q26: What is the difference between EHR and EMR?**

**Answer:**
- **EMR (Electronic Medical Record)** — Digital version of a patient's paper chart within a *single* healthcare provider. Example: one hospital's records.
- **EHR (Electronic Health Record)** — A broader system designed to share records *across* multiple healthcare providers. It follows the patient, not the hospital.

MediLocker is an **EHR** because:
- Patients can share records with any doctor
- Records exist in the cloud, not tied to one hospital
- QR and NFC sharing enable cross-provider access
- The patient (not the hospital) controls data access

---

**Q27: What is the difference between a hash and encryption?**

**Answer:**
- **Hashing** (SHA-256, bcrypt) — **One-way** transformation. You cannot get the original data back from the hash. Used for passwords and data integrity verification.
- **Encryption** (AES-128, AES-256) — **Two-way** transformation. Data can be encrypted and decrypted with the correct key. Used for protecting data confidentiality.

In MediLocker:
- Passwords are **hashed** (bcrypt) — irreversible
- Database at rest is **encrypted** (AES-256) — reversible with key
- Blockchain stores **hashes** (SHA-256) — for integrity verification
- NFC card uses **encryption** (AES-128) — protects write access

---

**Q28: What is the difference between public and private blockchain?**

**Answer:**
| Aspect | Public (Ethereum, Bitcoin) | Private (Hyperledger Fabric) |
|--------|--------------------------|------------------------------|
| **Access** | Anyone can join | Invitation/permission needed |
| **Visibility** | All transactions visible to everyone | Only authorized members see data |
| **Identity** | Anonymous/pseudonymous | Known identities |
| **Consensus** | PoW/PoS (slow, expensive) | Raft/BFT (fast, free) |
| **Speed** | 15–60 seconds | 1–3 seconds |
| **Cost** | Gas fees per transaction | $0 per transaction |
| **Use case** | Cryptocurrency, DeFi | Enterprise, Healthcare, Supply Chain |

We use **Hyperledger Fabric (private)** because healthcare data requires privacy, and we don't want to pay gas fees for every audit entry.

---

**Q29: Can a doctor create fake records for a patient?**

**Answer:** While a doctor with approved access can create records for a patient, the system provides multiple safeguards:
1. **Blockchain audit trail** — Every record creation is permanently logged with the doctor's ID and timestamp. The doctor cannot deny creating it.
2. **SHA-256 hashing** — The exact content of the record at creation time is fingerprinted. Any later modification is detectable.
3. **Patient visibility** — The patient immediately sees the new record in their dashboard and receives an email notification.
4. **Admin oversight** — System administrators can monitor all activities.
5. **Non-repudiation** — The doctor's JWT token (which contains their verified identity) is logged with each action, providing strong attribution.

This doesn't prevent a malicious doctor from creating a false record, but it ensures **full accountability and traceability** — which serves as a strong deterrent.

---

**Q30: How would you scale this system to handle millions of users?**

**Answer:** The current architecture supports scaling through:
1. **Stateless backend** — JWT authentication means any server instance can handle any request. We can add more Render instances behind a load balancer.
2. **MongoDB Atlas auto-scaling** — Atlas can scale from free tier to dedicated clusters (M10–M700) with automatic sharding.
3. **Cloudflare R2 CDN** — Already globally distributed, handles unlimited concurrent file access.
4. **Vercel Edge Network** — Frontend served from edge nodes worldwide, handling millions of requests.
5. **Horizontal scaling** — Add more backend instances, each connecting to the same MongoDB cluster and Fabric network.

For millions of users, additional upgrades would include:
- **Redis/Memcached** — For caching frequent database queries
- **Message queues (RabbitMQ/Kafka)** — For asynchronous blockchain logging
- **Read replicas** — MongoDB secondary nodes for read-heavy workloads
- **Kubernetes** — For orchestrating multiple backend and blockchain containers
- **CDN for frontend assets** — Already provided by Vercel

---

> **Final Tip:** When answering questions, be confident, use the technical terms correctly, and always connect your answer back to the project. If you don't know something, say "That's outside the current scope of our implementation, but in a production environment, we would handle it by..." — this shows maturity and realistic thinking.

**Good luck with your presentation! 🎓**
