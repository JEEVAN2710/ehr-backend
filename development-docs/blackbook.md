# MediLocker: A Cloud-Based Electronic Health Record Management System with Blockchain-Backed Audit Trail

---

## Contents

| No. | Chapter | Page |
|-----|---------|------|
| 1 | Introduction | 1 |
| 2 | Literature Survey | 3 |
| 3 | Proposed Methodology | 6 |
| 3.1 | Proposed System | 6 |
| 3.2 | Security Mechanisms | 8 |
| 3.3 | Blockchain Integration | 9 |
| 3.4 | Key Features | 10 |
| 4 | Software and Hardware Requirements | 12 |
| 5 | Requirement Analysis | 13 |
| 6 | System Design | 15 |
| 7 | Project Planning | 19 |
| 8 | Implementation | 20 |
| 9 | Results and Discussions | 22 |
| 10 | Screenshots of Project | 24 |
| 11 | Conclusion and Future Scope | 27 |
| 12 | References | 28 |

---

## Abstract

This project presents **MediLocker**, a secure, cloud-based Electronic Health Record (EHR) management system designed to address critical challenges in healthcare data security, patient autonomy, and affordable deployment. The system implements a three-tier architecture using React.js for the frontend, Node.js with Express.js for the backend, MongoDB Atlas for database management, and Cloudflare R2 for distributed medical file storage. A key innovation is the patient-centric access control model, where doctors must request permission to view records and patients retain full authority to approve or deny access. The system features JWT-based stateless authentication, OTP email verification, bcrypt password hashing, role-based access control supporting four user roles (Patient, Doctor, Lab Assistant, Admin), and QR code–based temporary record sharing for emergency scenarios. To ensure data integrity, all record operations are logged on a Hyperledger Fabric v2.5 blockchain as immutable audit entries — storing only cryptographic SHA-256 hashes on-chain, never actual patient data. Performance evaluation demonstrates sub-second API response times, secure concurrent session handling, and 99.9% uptime through managed cloud infrastructure. The system achieves enterprise-level EHR functionality at a deployment cost of $0–$200/month, compared to $500K+ for commercial alternatives, making it accessible to small clinics and telemedicine platforms.

**Keywords:** Electronic Health Records, Cloud Computing, Blockchain, Hyperledger Fabric, Access Control, Healthcare Security, JWT Authentication, Patient-Centric Design

---

## 1. Introduction

Every year, thousands of patients arrive at emergency rooms unconscious, unresponsive, or unable to communicate. In those critical first minutes, doctors are forced to make treatment decisions without knowing the patient's blood group, allergies, pre-existing conditions, or current medications. A wrong drug administered to an allergic patient, or a blood transfusion of the incorrect type, can turn a survivable accident into a fatality. The information exists — locked away in hospital databases, paper files, or mobile applications that require passwords, internet connectivity, and the patient's conscious cooperation to access.

This is a fundamental failure of modern healthcare information systems. The data meant to save lives is unavailable at the exact moment it is needed most.

**MediLocker** was designed to solve this problem. At its core, it is a secure Electronic Health Record (EHR) management system — but what sets it apart is a physical innovation: a tamper-resistant smart card carried by the patient. In an emergency, a first responder simply taps this card against any smartphone. No application installation is required. No internet login. No password. The patient's critical medical data appears on screen within seconds.

### The Adaptive Display Innovation

What makes this system truly novel is how the card responds differently depending on the device it is tapped against:

- **Screen 1 — No Application Installed:** If the rescuer's phone does not have the MediLocker application, the card automatically opens a secure web page displaying the patient's emergency information in plain text — name, age, blood group, allergies, emergency contact number. This works on any smartphone manufactured in the last decade.

- **Screen 2 — Application Installed but Not Opened:** If the MediLocker application is installed on the device, the system detects this and displays a richer "card-style" summary — including the patient's profile photograph, verified identity, and key medical indicators in a visually organized layout.

- **Screen 3 — Full Emergency Access:** When the rescuer chooses to view the complete emergency profile, the system presents a detailed medical screen showing the patient's full allergy list, chronic conditions, recent surgical history, current medications, and multiple emergency contacts — all retrieved securely from the cloud in real time.

This three-tier adaptive display ensures that life-saving information is always accessible, regardless of the technical capability of the receiving device.

### Beyond Emergency Access

MediLocker is not limited to emergencies. It serves as a complete health record management platform where:

- **Patients own their data.** Unlike traditional systems where hospitals control access, MediLocker puts the patient in charge. Doctors must send a formal request, and only the patient can approve or deny it.
- **Every access is permanently recorded.** The system maintains an immutable audit trail using blockchain technology. Every time a record is viewed, modified, or shared, a tamper-proof cryptographic entry is created. If anyone — including a system administrator — attempts to secretly alter a medical file, the system will mathematically detect and flag the tampering.
- **Sharing is instant and controlled.** Patients can generate time-limited QR codes to share their records with anyone temporarily. After the set duration expires, access is automatically revoked.
- **Cost is nearly zero.** While commercial EHR systems cost healthcare providers $500,000 to $10 million to deploy, MediLocker achieves the same functionality using cloud infrastructure at a cost of $0–$200 per month — making it accessible to small clinics, rural health centers, and individual practitioners.

### 1.1 Objectives

1. To enable instant emergency medical data access by tapping a physical smart card on any smartphone — without requiring application installation, internet authentication, or patient cooperation.
2. To implement three adaptive display modes that automatically adjust the information presented based on the receiving device's capabilities.
3. To build a patient-centric permission system where healthcare providers must request and receive explicit patient approval before accessing any medical records.
4. To maintain a tamper-proof, blockchain-based audit trail that cryptographically logs every record access, modification, and sharing event — making unauthorized alterations mathematically detectable.
5. To support time-limited QR code–based record sharing for controlled emergency and temporary access scenarios.
6. To provide role-based access for four user types — Patient, Doctor, Lab Assistant, and Administrator — each with distinct permissions.
7. To achieve enterprise-level functionality at a deployment cost of $0–$200/month, eliminating the cost barrier that prevents small clinics and developing-region healthcare providers from adopting digital health records.



## 2. Literature Survey

### 2.1 Global Academic Overview

| Title/Year | Abstract | Conclusion | Technology Used | Drawbacks | What to Upgrade |
|------------|----------|------------|-----------------|-----------|-----------------|
| **25 Years of Electronic Health Record Implementation (2025)** | Examines EHR implementation process over 25 years, focusing on process-driven success and ongoing challenges | Seven strategies recommended for effective EHR rollout; highlights the importance of adaptability and stakeholder involvement | EHR platforms, interoperability frameworks, process-driven modules | Complex, costly integration, varying adoption rates | Automate onboarding, robust APIs, and predictive analytics for system monitoring |
| **Improving healthcare quality by unifying the American EMR system (2024)** | Explores unified EMR for enhanced interoperability and care | A unified system transforms US healthcare delivery, leveraging AI for data-driven insight | EMR, AI/ML, telemedicine integration | Fragmented data, resistance to standardisation | Integrate blockchain for data provenance and cross-platform record access |
| **Technological progress in electronic health record system (2021)** | Reviews advancements in EHR, including mobile, cloud, and advanced analytics | Digital advancements (mobile/cloud) crucial for scalable modern EHRs | Mobile apps, cloud computing, advanced analytics | Security, user adoption, legacy system limitations | Improve role-based access and modular plug-in features for expansion |
| **Frequency of Electronic Personal Health Record Use in US Elders (2025)** | Integrates technology acceptance models for ePHR adoption among aging population | User-friendly design and education impact adoption among older adults | EPHR, usability frameworks, patient-access modules | Usability barriers, low digital literacy | Gamify onboarding, add support/learning portals, voice navigation |
| **TAM/UTAUT-based Adoption of EPHR in Resource-Limited Settings (2025)** | Evaluates adoption using Technology Acceptance Model; digital literacy is key | Attitude and ease of use drive ePHR acceptance | TAM modelling, digital literacy training | Reluctance, lack of awareness, poor training | Personalized UX, AI-powered onboarding, targeted ePHR modules for local needs |
| **Improving the Electronic Health Record: Getting What We Need (2013)** | Observational studies lead to workflow and documentation improvement ideas | EHR can benefit from problem-oriented records and better clinical decision support | Clinical decision support, workflow analysis, and info buttons | Over-documentation, inefficient workflows | Context-driven documentation, customizable clinician dashboards |
| **Strategies to Boost EHR Efficiency (2025)** | Focuses on standardising data entry for improved EHR efficiency and usability | Emphasises the role of UI/UX and workflow automation in effective systems | Standardised data entry protocols, UI/UX best practices | Data inconsistency, cumbersome navigation | Implement AI for smart form suggestions, mobile-optimised workflows |
| **Benefits and drawbacks of electronic health record systems (2011)** | Detailed pros and cons of EHRs, including costs, productivity, and unintended consequences | Despite drawbacks, EHRs are beneficial at societal level, but privacy risks remain | EHR software, privacy audit tools, role-based access | High costs, privacy/security, workflow change, error risk | Privacy-preserving AI, decentralized consent management, fast failover for downtime |

### 2.2 Existing EHR Systems (India)

**Ayushman Bharat Digital Mission (ABDM)** is the Government of India's national initiative to create a unified digital health ecosystem. It assigns each citizen a 14-digit ABHA (Ayushman Bharat Health Account) ID that links health records across hospitals, clinics, and labs. ABDM follows a federated architecture where records stay at the source and are shared only with patient consent. However, ABDM does not provide a tamper-proof blockchain audit trail, does not support NFC-based offline emergency access, and depends on institutional participation for data flow.

**Practo** is one of India's largest healthcare platforms. Its practice management software, Practo Ray, is ABDM-compliant and allows doctors to generate digital health records linked to a patient's ABHA ID. Practo uses ISO 27001 certified, HIPAA-compliant cloud infrastructure but does not implement blockchain-based audit logging or NFC emergency access.

**Eka Care** is a prominent Indian EHR/EMR startup deeply integrated with ABDM. It focuses on AI-driven clinical documentation (Eka Scribe) and ABDM-compliant record digitization. While Eka Care acknowledges the benefits of blockchain for security, its operational focus remains on AI efficiency rather than implementing an immutable blockchain audit trail.

**Khushi Baby** is an Indian non-profit that uses NFC-enabled wearable pendants (resembling traditional *Tabeez* amulets) for maternal and child healthcare in rural Rajasthan. Community health workers scan the NFC pendant using a smartphone app to access or update immunization and health data — even without internet connectivity. Data is synced to the cloud when a network becomes available. Khushi Baby demonstrates the viability of NFC for health data in India but is limited to community health worker use, does not offer patient-facing web or mobile apps for record management, and does not incorporate blockchain for audit logging.






**Key gaps identified:**

1. **No NFC + EHR + Blockchain combination exists.** Khushi Baby uses NFC but has no blockchain or full EHR. MedRec uses blockchain but has no NFC. No surveyed system combines all three.
2. **Emergency access is poorly addressed.** Existing systems require authentication, app installation, or internet connectivity to access emergency health data — which may not be available during an actual emergency.
3. **Blockchain adoption in Indian EHR is near zero.** While ABDM mandates consent-based access, it provides no tamper-proof mechanism to verify whether records have been secretly altered in the database.
4. **Adaptive NFC display is unexplored.** No existing system adapts its interface based on whether the receiving device has the related application installed, offering three different experiences (basic text, styled card, full emergency screen).
5. **Cost remains a major barrier.** Enterprise systems like Epic and Cerner cost $500K–$10M, making them inaccessible to small clinics, rural hospitals, and developing-region healthcare providers.

MediLocker addresses all five of these gaps through a cloud-native architecture combining NFC emergency access, Hyperledger Fabric blockchain audit trail, patient-controlled data sharing, adaptive NFC display, and a deployment cost of $0–$200/month.

---

## 3. Proposed Methodology

### 3.1 Proposed System

MediLocker follows a **three-tier architecture** separating presentation, application logic, and data persistence layers. The detailed architecture diagram is presented in Section 6.1.

**Backend** is built on Node.js with Express.js, providing RESTful APIs for authentication, record management, access requests, file uploads, blockchain operations, and admin functions. It uses Helmet.js for security headers, express-rate-limit for API throttling, and express-validator for input validation.

**Frontend** is built with React.js 19 and Vite as the build tool. It implements role-based dashboards for patients, doctors, lab assistants, and administrators. Key libraries include React Router for navigation, Lucide React for icons, and qrcode.react for QR code generation.

**Database** uses MongoDB Atlas with Mongoose ODM for schema validation. Six collections are used: Users, MedicalRecords, OTPs, AccessRequests, AuditLogs, and ShareTokens. All data is encrypted at rest with AES-256.

**File Storage** uses Cloudflare R2 (S3-compatible) for medical files. Files are uploaded via multer middleware and stored with presigned URLs that expire after 5 minutes. Supported formats include PDF, JPEG, and PNG up to 10 MB.

### 3.2 Security Mechanisms

**JWT Authentication:** The system uses JSON Web Tokens for stateless authentication. Access tokens expire in 15 minutes, refresh tokens in 7 days. Tokens carry user ID and role, enabling horizontal scaling without server-side sessions.

**OTP Email Verification:** Two-step registration where a 6-digit OTP is sent via email (Nodemailer with Gmail SMTP). OTPs expire in 5 minutes with a maximum of 3 attempts.

**Password Hashing:** Passwords are hashed using bcrypt with 10 salt rounds (~100ms per hash). Minimum requirements enforce 8 characters with uppercase, lowercase, digit, and special character.

**Role-Based Access Control (RBAC):** Four roles with distinct privileges:

| Role | Permissions |
|------|------------|
| Patient | View own records, share records, manage access requests, generate QR codes |
| Doctor | Create records for patients, request access, view shared/approved records |
| Lab Assistant | Upload test results for patients |
| Admin | User management, system statistics, full access |

**Additional Security:** Rate limiting (100 requests/15 min per IP), CORS whitelisting, MongoDB injection prevention via Mongoose ODM, XSS prevention by React, and CSRF mitigation through token-based authentication.

### 3.3 Blockchain Integration

The system integrates **Hyperledger Fabric** for immutable audit trail logging. A custom chaincode written in Go is deployed on a Fabric v2.5 network with 2 peer nodes, 1 orderer node, and Raft consensus.

**How it works:**
1. Every time a record is created, viewed, updated, deleted, or shared, the backend computes a SHA-256 hash of the record data.
2. This hash (not the actual medical data) is logged on the blockchain along with the action type, user ID, and timestamp.
3. To verify integrity, the system compares the current data hash with the hash stored on the blockchain. If they match, the record has not been tampered with.

**Chaincode Functions:**
- `LogAudit` — Creates an immutable audit entry with record ID, action, data hash, and metadata.
- `GetRecordAudits` — Retrieves all audit entries for a specific record.
- `VerifyIntegrity` — Compares current data hash with stored blockchain hash.
- `GetAuditCount` — Returns total number of audit entries.

The system also includes a **Solidity smart contract** for Polygon blockchain as an alternative public blockchain option, providing public verifiability on PolygonScan at ~$0.01 per transaction.

**Important:** Only cryptographic hashes are stored on the blockchain — no Protected Health Information (PHI) is ever written to it, ensuring HIPAA compliance.

### 3.4 Key Features

**Access Request Workflow:**
A bidirectional permission system where doctors request access and patients approve or deny:
1. Doctor searches for a patient by email and submits an access request.
2. Patient receives an email notification and views the request in their dashboard.
3. Patient approves or denies the request.
4. If approved, the doctor gains read access to all patient records.
5. Duplicate requests are prevented by the system.

**QR Code-Based Temporary Sharing:**
For emergency scenarios requiring rapid information access:
1. Patient generates a QR code for a specific record with a 24-hour expiration.
2. Anyone scanning the QR code can view the record without authentication.
3. After expiration, the token becomes invalid.
4. All QR-based access events are logged on the blockchain.

**NFC Smart Card Integration:**
The Android app integrates with **LINQS® DESFire EV1 8K NFC cards** for offline emergency medical data access:
1. Patient emergency information (name, blood group, allergies, emergency contact) is written to the NFC card in NDEF format.
2. In an emergency, **any NFC-enabled phone** can tap the card to read the patient's critical medical data — no app installation, internet, or authentication required.
3. Role-based NFC permissions: Patients can only read their card, Doctors can read and update cards, Admins can initialize, reset, and manage cards.
4. NFC write keys are fetched securely from the backend API — never hardcoded in the app. Keys are stored in memory only and cleared on logout.
5. All NFC write operations are logged in the audit trail for accountability.

**Record Sharing and Notifications:**
- Individual record sharing with specific users.
- Email notifications on record creation, sharing, and access request events.
- In-app notification bell showing pending request count.
- File upload support (PDF, JPEG, PNG) with drag-and-drop interface.

### 3.5 Algorithms Used

The following algorithms are implemented across different layers of the system. Each algorithm describes the step-by-step process, the cryptographic technique applied, and its purpose.

---

**Algorithm 1: NFC Card Data Retrieval Flow**

This algorithm governs how emergency medical data is securely stored on a physical smart card and retrieved by any smartphone.

- **Step 1:** The user taps the NFC card on a mobile device. The mobile device reads a hidden routing link stored on the card's memory in NDEF (NFC Data Exchange Format).
- **Step 2:** The physical chip inside the card is secured using **AES-128 encryption** to ensure unauthorized parties cannot clone the hardware or extract the memory contents without the encryption key.
- **Step 3:** The mobile device requests the patient's data from the backend server. This request travels through a secure, encrypted tunnel using **TLS/HTTPS** protocol to prevent interception.
- **Step 4:** The server processes the request based on the data type:
  - **Public Details** (Profile Photo, Basic Name): Sent back instantly so first responders can identify the patient right away. Minimal decryption overhead ensures speed.
  - **Emergency Details** (Blood Group, Allergies, Conditions): The server retrieves this sensitive data from the database, which is encrypted at rest using **AES-256 encryption**. The server decrypts the data using the application master key and transmits it securely over the TLS channel.

---

**Algorithm 2: Blockchain Audit Trail and Integrity Verification**

This algorithm ensures every data access event is permanently recorded on a tamper-proof distributed ledger.

- **Step 1:** Anytime a doctor, first responder, or admin views, creates, updates, deletes, or shares a medical record, the system captures the User ID, Action Type, Record ID, and Timestamp.
- **Step 2:** The system takes the current state of the medical record data and condenses it into a unique, fixed-size mathematical fingerprint using the **SHA-256 (Secure Hash Algorithm 256-bit)** hashing function.
- **Step 3:** This digital fingerprint, along with the captured metadata, is submitted as a transaction proposal to the **Hyperledger Fabric** blockchain network, where the chaincode (smart contract) validates and permanently records it on the immutable ledger.
- **Step 4:** Because blockchain entries cannot be altered or deleted, the audit trail is strictly permanent. If an unauthorized user tries to tamper with a medical file in the centralized database, the system re-computes the SHA-256 hash and compares it with the hash stored on the blockchain. If the hashes do not match, the tampering is immediately detected and flagged.

---

**Algorithm 3: Password Hashing and Authentication**

This algorithm protects user credentials using one-way cryptographic hashing and issues stateless authorization tokens.

- **Step 1:** When a user creates an account, the system does not save the actual plaintext password. Instead, the system generates a random cryptographic "salt" and processes the password through the **Bcrypt** hashing algorithm with a work factor of 10 (cost factor). Only the resulting scrambled hash and salt are stored in the database. If a database breach occurs, attackers only gain access to computationally irreversible hashed text.
- **Step 2:** When a user logs in, the system takes the entered password, applies the same Bcrypt process with the stored salt, and compares the output against the stored hash. If the hashes match, authentication is successful.
- **Step 3:** Upon successful authentication, the system issues a temporary authorization token (JWT — JSON Web Token). This token carries the User ID and Role, and is cryptographically signed using the **HMAC-SHA256** algorithm with a private server-side secret key. The access token expires in 15 minutes and the refresh token expires in 7 days.
- **Step 4:** For every subsequent request (upload file, view record, share record), the application presents this token to the server. The server recalculates the HMAC-SHA256 signature and verifies it mathematically — granting or denying access instantly without querying the database for session state.

---

**Algorithm 4: One-Time Password (OTP) Verification**

This algorithm provides a second layer of identity verification during user registration via a time-limited, single-use numeric code.

- **Step 1:** When a user registers, the system generates a random 6-digit numeric code using a pseudorandom number generator (PRNG). The code is guaranteed to be between 100000 and 999999.
- **Step 2:** All previously issued, unverified OTPs for the same email address are immediately invalidated to prevent reuse of old codes.
- **Step 3:** The newly generated OTP is saved in the database with a strict **5-minute Time-To-Live (TTL)** expiration. After 5 minutes, the OTP becomes permanently invalid.
- **Step 4:** The OTP is delivered to the user's registered email address via an encrypted SMTP connection.
- **Step 5:** When the user submits the OTP, the system checks three conditions: (a) the code matches, (b) it has not expired, and (c) the number of failed attempts is below 3. If all conditions pass, the identity is verified. After 3 failed attempts, the OTP is force-expired and a new one must be requested.

---

**Algorithm 5: Cryptographic Token Generation for Record Sharing**

This algorithm generates secure, time-limited access tokens that allow temporary access to patient records via QR codes or NFC links without requiring authentication.

- **Step 1:** When a patient initiates record sharing, the system generates a 32-byte (256-bit) cryptographically secure random token using the operating system's **CSPRNG (Cryptographically Secure Pseudo-Random Number Generator)** via `crypto.randomBytes(32)`. This ensures the token is unpredictable and cannot be guessed by brute force.
- **Step 2:** The token is encoded in a URL-safe Base64 format and stored in the database with the Patient ID, a configurable expiration duration (4 hours, 24 hours, or 7 days), and an access counter.
- **Step 3:** The token is embedded in a shareable URL that can be rendered as a QR code or written to an NFC card. Anyone with the URL can access the patient's records without logging in.
- **Step 4:** On each access, the system validates the token's existence and checks the expiration timestamp. Expired tokens are automatically purged from the database using a TTL index, ensuring no stale access points remain.
- **Step 5:** Every access event through the token is logged — including the accessor's identity (if authenticated) and the timestamp — creating a traceable history of who viewed the shared records.

---

**Algorithm 6: Role-Based Access Control (RBAC)**

This algorithm enforces hierarchical permission checks on every API request to ensure users can only perform actions authorized for their assigned role.

- **Step 1:** During registration, each user is assigned one of four roles: Patient, Doctor, Lab Assistant, or Administrator. The role is stored as part of the user's profile in the database.
- **Step 2:** When a user makes any API request, the system first executes Algorithm 3 (JWT verification) to authenticate the user and extract the role from the token payload.
- **Step 3:** Before executing the requested operation, the system passes the user's role through an authorization middleware. Each API endpoint is pre-configured with a list of allowed roles (e.g., only "patient" can approve access requests; only "doctor" and "labassistant" can create records for other patients; only "admin" can activate or deactivate user accounts).
- **Step 4:** If the user's role is present in the allowed roles list, the request proceeds. If not, the system immediately returns an "Access Denied" response with a 403 status code, and the operation is blocked.
- **Step 5:** This check runs on every single protected API endpoint, ensuring that even if a user crafts a manual API request outside the application, the server will reject any unauthorized actions.

---



## 4. Software and Hardware Requirements

### 4.1 Software Requirements

| Component | Technology |
|-----------|-----------|
| Backend Runtime | Node.js 18 LTS |
| Backend Framework | Express.js 4.18 |
| Frontend Framework | React.js 19 |
| Build Tool | Vite 7 |
| Database | MongoDB Atlas |
| File Storage | Cloudflare R2 |
| Blockchain | Hyperledger Fabric 2.5 |
| Chaincode Language | Go |
| Containerization | Docker + WSL 2 |
| Backend Hosting | Render |
| Frontend Hosting | Vercel |
| Version Control | Git + GitHub |
| IDE | Visual Studio Code |

### 4.2 Hardware Requirements

**Development Machine:**

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| Processor | Intel Core i5 | Intel Core i7 |
| RAM | 8 GB | 16 GB |
| Storage | 256 GB SSD | 512 GB SSD |
| OS | Windows 10 (WSL 2) | Windows 11 (WSL 2) |
| Network | Broadband Internet | High-speed WiFi |

**NFC Hardware:**

| Component | Specification |
|-----------|---------------|
| NFC Card | LINQS® DESFire EV1 8K PVC NFC Card |
| Card Storage | 8 KB (8,192 bytes) |
| Card Features | AES-128 encryption, multiple applications, access control |
| Card Standard | ISO 14443-4, NFC Forum Type 4 |
| Mobile Device | Android 8.0+ with NFC hardware |
| NFC Protocol | NDEF (NFC Data Exchange Format) for emergency data |

---

## 5. Requirement Analysis

### 5.1 Functional Requirements

**FR-01: User Registration and Authentication** — Users register with email, password, and role. A 6-digit OTP is sent for verification (5-minute expiry, max 3 attempts). JWT tokens are issued upon verification.

**FR-02: Login and Session Management** — Login with email/password returns access token (15 min) and refresh token (7 days). Rate limiting allows 5 login attempts per 15 minutes.

**FR-03: Medical Record Management** — Users can create records with title, description, type (prescription, lab test, scan, report), and file attachment (up to 10 MB). Records support pagination, viewing, updating, and deletion.

**FR-04: Record Sharing** — Patients can share individual records with specific users, revoke access, and generate QR codes for temporary time-limited sharing.

**FR-05: Access Request Workflow** — Doctors can request access to patient records. Patients can approve or deny requests. Approved requests grant read access to all patient records. Email notifications are sent at each step.

**FR-06: Blockchain Audit Trail** — Every record operation generates a SHA-256 hash logged to the blockchain. Users can verify record integrity and view audit history timelines.

**FR-07: Admin Dashboard** — Admins can view all users, filter by role/status, activate/deactivate accounts, and view system statistics.

**FR-08: Profile Management** — Users can view/update their profile and change their password.

**FR-09: NFC Smart Card Operations** — The Android app supports NFC card reading and writing. Patients can read their emergency data from the card (offline). Doctors can read and update patient emergency data on cards after backend key authentication. Admins can initialize new cards, reset existing cards, and view card details. Emergency data is stored in standard NDEF format readable by any NFC phone without the app.

### 5.2 Non-Functional Requirements

**Security** — HTTPS/TLS encryption in transit, AES-256 encryption at rest, bcrypt password hashing, Helmet.js security headers, rate limiting, CORS protection, and MongoDB injection prevention.

**Performance** — API responses under 500ms for reads, under 2 seconds for writes, database queries under 20ms on indexed fields. Handles 50+ concurrent users.

**Scalability** — Stateless JWT enables horizontal scaling. MongoDB Atlas auto-scales. Cloudflare R2 provides unlimited storage. Vercel provides edge CDN caching.

**Availability** — Backend: 99.9% uptime (Render). Frontend: 99.99% (Vercel). Database: 99.995% (MongoDB Atlas). Storage: 99.999999999% durability (R2).

**Usability** — Responsive design, intuitive navigation, clear error messages, loading indicators, and confirmation modals for destructive actions.

---

## 6. System Design

### 6.1 Architecture Overview

*(Refer to the Architecture Diagram below)*

The system architecture is organized into **seven interconnected layers**, each responsible for a distinct functional domain. The diagram illustrates the complete data flow from the physical NFC card tap to the blockchain audit ledger.

**1. NFC Access Layer (Top-Left)**

This layer handles the physical-to-digital bridge. When the NFC Smart Card (secured with AES-128 encryption) is tapped on a mobile phone, the system reads the embedded NDEF payload and routes the request to one of three adaptive NFC Views:
- **No App — Basic View:** A plain-text emergency information page rendered in the phone's default browser.
- **App Installed — Card View:** A styled card interface displaying the patient's profile photo, name, and critical medical indicators.
- **Full Emergency Data:** A detailed emergency screen showing allergies, conditions, surgical history, medications, and emergency contacts.

The mobile phone sends an HTTPS/TLS request to the Backend API to fetch the relevant patient data.

**2. Cloud Storage Layer (Left)**

Cloudflare R2 object storage holds all medical files — PDFs, diagnostic images, and patient profile photos. The NFC card stores a Public Proxy URL that points to the patient's profile photo on Cloudflare R2, enabling the photo to load when the card is tapped. All file access is controlled via time-limited Presigned URLs generated by the backend.

**3. User Interfaces Layer (Center-Left)**

Two client applications interact with the backend via REST API + JWT authentication:
- **Android App** — for NFC card reading/writing, record viewing, and patient self-upload.
- **React Web App** — for full dashboard access by Patients, Doctors, Lab Assistants, and Admins.

**4. Backend API Layer (Center)**

The core processing engine built on Node.js + Express.js. It receives all API requests and routes them through a set of Backend Services:
- **JWT + RBAC** — Verifies authorization tokens and enforces role-based permissions.
- **Bcrypt Hashing** — Scrambles user passwords before database storage.
- **SHA-256 Hashing** — Generates cryptographic fingerprints of medical records for blockchain logging.
- **Multer Upload** — Handles file upload processing and forwards files to Cloudflare R2.
- **OTP Verification** — Manages the generation, delivery, and validation of one-time passwords for email verification.

The backend connects downward to the Database Layer via Mongoose ODM and upward to the Blockchain Layer by submitting SHA-256 audit hashes.

**5. Database Layer (Bottom-Right)**

MongoDB Atlas (encrypted with AES-256 at rest) stores all structured data across three primary collections:
- **Users** — Account profiles, hashed passwords, roles, verification status.
- **Medical Records** — Record metadata, file references, sharing permissions.
- **Audit Logs** — Local copies of blockchain audit entries for fast querying.

Additional collections include OTPs, AccessRequests, and ShareTokens.

**6. Blockchain Layer (Top-Right)**

Hyperledger Fabric v2.5 serves as the tamper-proof audit ledger. The backend sends a Log Audit Hash to the blockchain after every record operation. The Chaincode sub-layer contains:
- **Medical-Audit Chaincode** (written in Go) — Executes the LogAudit, VerifyIntegrity, GetRecordAudits, and GetAuditCount functions.
- **Immutable Ledger** — The permanent, unalterable chain of blocks where all audit entries are stored. SHA-256 Hash Verification flows back to the backend to confirm data integrity.

**7. Security Layer (Bottom-Left)**

A cross-cutting layer that protects every interaction across the system:
- **HTTPS/TLS** — Encrypts all data in transit between client and server.
- **AES-256 at Rest** — Encrypts all data stored in the database.
- **JWT + HMAC-SHA256** — Signs and verifies all authorization tokens.
- **Helmet.js + Rate Limiting** — Adds security headers and throttles excessive API requests to prevent abuse.


### 6.2 Database Design

The system uses six MongoDB collections:

| Collection | Purpose | Key Fields |
|------------|---------|------------|
| Users | User accounts | email (unique), password (hashed), role, isVerified |
| MedicalRecords | Health records | patientId, title, recordType, files[], sharedWith[], qrCode |
| OTPs | Email verification | email, otp (hashed), attempts, expiresAt (TTL) |
| AccessRequests | Doctor-patient permissions | doctorId, patientId, status (pending/approved/denied) |
| AuditLogs | Access logging | userId, recordId, action, dataHash, transactionHash |
| ShareTokens | Bulk sharing tokens | token (unique), patientId, expiresAt (TTL) |

### 6.3 API Design

The system exposes 30+ RESTful API endpoints organized into six modules:

| Module | Base Path | Key Operations |
|--------|-----------|----------------|
| Auth | `/api/auth` | Register, verify OTP, login, refresh token, profile, change password |
| Records | `/api/records` | Create, list, view, update, delete, share, add files |
| Access Requests | `/api/access-requests` | Create, list received/sent, approve, deny, cancel |
| Upload | `/api/upload` | Get presigned upload URL, confirm upload |
| Blockchain | `/api/blockchain` | Get audit trail, verify integrity, get stats |
| Admin | `/api/admin` | List users, update status, system statistics |

All responses follow a consistent JSON format with `success`, `message`, and `data` fields.

### 6.4 Use Case Diagram

```
                    ┌─────────────────────────────┐
                    │      MediLocker System       │
                    │                              │
   ┌───────┐       │  • Register / Login          │
   │Patient │──────►│  • View Own Records          │
   │        │       │  • Share Records (QR/User)   │
   └───────┘       │  • Manage Access Requests    │
                    │  • Upload Records            │
   ┌───────┐       │  • View Blockchain Audit     │
   │Doctor  │──────►│  • Create Records            │
   │        │       │  • Request Patient Access    │
   └───────┘       │  • View Shared Records       │
                    │                              │
   ┌───────┐       │  • Manage Users              │
   │Admin   │──────►│  • View System Stats         │
   └───────┘       │  • Monitor Audit Trail       │
                    └─────────────────────────────┘
```

### 6.5 Sequence Diagram — Record Creation with Blockchain Audit

```
Doctor      Frontend      Backend      MongoDB    R2 Storage   Blockchain
  │             │             │            │           │            │
  │─Upload Form─►             │            │           │            │
  │             │─POST /api/──►            │           │            │
  │             │  records    │            │           │            │
  │             │             │─validate───►           │            │
  │             │             │─upload file────────────►            │
  │             │             │─save record─►          │            │
  │             │             │─compute hash──────────────────────►│
  │             │             │─LogAudit(hash)────────────────────►│
  │             │             │◄────────TX ID─────────────────────│
  │             │◄─201 Created│            │           │            │
  │◄──Success───│             │            │           │            │
```

### List of Tables
Table 1: Model Architecture and Training Details	12
Table 2: Pooling and Custom Layers	13
Table 3: Performance of models with CLAHE	40
Table 4: Performance of models without CLAHE	40
Table 5: Percent accuracy gained after applying CLAHE on the dataset	40
Table 6: Accuracy improvement when ensemble methods are applied on CLAHE trained models	42


---

## 7. Project Planning

| Phase | Duration | Activities |
|-------|----------|------------|
| Research & Planning | Week 1–2 | Literature review, requirement analysis, technology selection |
| Backend Development | Week 3–5 | Express.js APIs, MongoDB models, authentication, file upload |
| Frontend Development | Week 6–8 | React UI, dashboards, record management, sharing |
| Access Control | Week 9–10 | Access requests, QR sharing, notifications |
| Blockchain Integration | Week 11–12 | Fabric network, chaincode, backend integration |
| Testing & Deployment | Week 13–14 | Testing, Render+Vercel deployment, documentation |

### 7.1 Gantt Chart

```
Week:       1  2  3  4  5  6  7  8  9 10 11 12 13 14
Research    ██ ██
Backend        ██ ██ ██ ██
Frontend                  ██ ██ ██
Access Ctrl                        ██ ██
Blockchain                              ██ ██
Testing                                      ██ ██
```

---

## 8. Implementation

### 8.1 Technologies Used

| Layer | Technology | Purpose |
|-------|-----------|---------|
| Backend | Node.js + Express.js | REST API server |
| Database | MongoDB Atlas + Mongoose | Data storage and validation |
| File Storage | Cloudflare R2 (AWS SDK v3) | Medical file storage |
| Auth | jsonwebtoken + bcryptjs | JWT tokens and password hashing |
| Email | Nodemailer (Gmail SMTP) | OTP and notification emails |
| Security | Helmet.js + express-rate-limit | Headers and throttling |
| Frontend | React.js 19 + Vite 7 | Web application |
| UI | React Router + Lucide React | Navigation and icons |
| QR Codes | qrcode.react | QR code generation |
| Blockchain | Hyperledger Fabric 2.5 | Immutable audit trail |
| Chaincode | Go | Blockchain smart contract |
| Smart Contract | Solidity (Hardhat) | Public blockchain option |

### 8.2 Key Implementation Details

**Authentication Flow:** The backend validates credentials, generates JWT tokens (access + refresh), and returns them to the client. The frontend stores tokens in localStorage and attaches them to every API request via Axios interceptors. Expired tokens trigger automatic logout.

**File Upload Process:** Files are accepted via multer middleware (in-memory buffer, no disk storage), validated for type and size, uploaded to Cloudflare R2 with a unique key (`userId/timestamp_filename`), and the R2 key is stored in the MongoDB record. When viewing, a presigned URL (5-minute expiry) is generated on-demand.

**Blockchain Audit Process:** The backend communicates with Hyperledger Fabric by executing peer CLI commands through Docker containers running in WSL. Every record operation computes a SHA-256 hash of the data and invokes the `LogAudit` chaincode function. The transaction ID is stored in the audit log.

**Access Request System:** When a doctor requests access, the system creates an AccessRequest document with "pending" status. The patient receives an email and in-app notification. Upon approval, the doctor's subsequent record queries include the patient's records. A compound unique index on (doctorId, patientId) prevents duplicate requests.

**QR Code Sharing:** A cryptographic token is generated using SHA-256 and stored with a 24-hour expiry. The frontend renders the token as a QR code. Scanning the QR opens a URL that returns the record without authentication — designed for emergency access.

**NFC Card Integration:** The Android app uses Android's NFC APIs (`android.nfc` package) to communicate with DESFire EV1 8K cards. Emergency data is formatted as a standard NDEF text record containing patient name, age, blood group, allergies, recent operations, and emergency contact information. Before writing, the app authenticates with the card using a write key fetched from the backend API over HTTPS. The key is held in memory only and cleared after the operation. NFC reading works entirely offline with no API calls, ensuring emergency data is always accessible. The app handles edge cases including tag loss during read/write, empty cards, unsupported card types, and NFC-disabled devices with clear error messages.

---

## 9. Results and Discussions

### 9.1 Performance Metrics

| Operation | Average Response Time |
|-----------|-----------------------|
| Record listing (paginated) | 245 ms |
| Single record retrieval | 180 ms |
| Record creation with file upload | 1,250 ms |
| User login | 320 ms |
| User registration (with OTP email) | 850 ms |
| Access request approval | 290 ms |
| File upload (1 MB to R2) | 780 ms |
| Presigned URL generation | 25 ms |
| Database query (indexed field) | 8–15 ms |

### 9.2 Security Testing Results

| Test | Result |
|------|--------|
| Expired/invalid JWT tokens rejected | ✅ Pass |
| Unauthorized record access blocked | ✅ Pass |
| Role enforcement on all routes | ✅ Pass |
| Weak passwords rejected | ✅ Pass |
| OTP reuse prevented | ✅ Pass |
| File size exceeding 10 MB rejected | ✅ Pass |
| NoSQL injection attempts blocked | ✅ Pass |
| XSS attempts escaped | ✅ Pass |
| Rate limiting enforced | ✅ Pass |
| Blockchain integrity verification working | ✅ Pass |

### 9.3 Comparison with Existing Systems

| Feature | MediLocker | Epic MyChart | OpenMRS |
|---------|------------|--------------|---------|
| Deployment | Cloud (PaaS) | On-premise/Cloud | Self-hosted |
| Monthly Cost | $0–$200 | $1,000+ | Free (hosting) |
| Patient Access Control | ✅ Granular | ❌ Limited | ⚠️ Basic |
| QR Sharing | ✅ Yes | ❌ No | ❌ No |
| Access Requests | ✅ Bidirectional | ❌ No | ❌ No |
| Blockchain Audit | ✅ Yes | ❌ No | ❌ No |
| Setup Time | 1 hour | Weeks–Months | Days |
| Mobile App | ✅ Android | ✅ iOS+Android | ⚠️ Third-party |

### 9.4 Key Findings

1. The system achieves sub-second response times for most read operations, meeting usability standards.
2. Blockchain audit logging adds minimal overhead (~2 seconds per transaction) while providing tamper-proof integrity verification.
3. The cost of deployment ($0–$200/month) is significantly lower than commercial alternatives ($500K+).
4. The patient-centric access request workflow is a distinguishing feature not found in major commercial EHR systems.
5. QR code–based emergency sharing provides a practical solution for time-critical medical scenarios.

---

## 10. Screenshots of Project

*(Insert screenshots below when printing the blackbook)*

**10.1 Landing Page**

*(Screenshot: MediLocker homepage with hero section, features overview, and call-to-action buttons)*

---

**10.2 Login Page**

*(Screenshot: Email and password login form with role-based redirection)*

---

**10.3 Signup Page with OTP Verification**

*(Screenshot: Registration form followed by 6-digit OTP input screen)*

---

**10.4 Patient Dashboard**

*(Screenshot: Patient's main dashboard showing records list, upload button, and notification bell)*

---

**10.5 Doctor Dashboard**

*(Screenshot: Doctor's dashboard with patient search, create record option, and access request status)*

---

**10.6 Create Record Page**

*(Screenshot: Form with title, description, record type dropdown, and file upload drag-and-drop zone)*

---

**10.7 View Record with Blockchain Audit Trail**

*(Screenshot: Record details with file preview and blockchain integrity verification badge + audit timeline)*

---

**10.8 Access Requests Page**

*(Screenshot: Incoming access requests with doctor name, message, and approve/deny buttons)*

---

**10.9 QR Code Sharing Modal**

*(Screenshot: Generated QR code with expiration countdown timer)*

---

**10.10 Admin Dashboard – User Management**

*(Screenshot: User management table with role filters, activate/deactivate toggles)*

---

**10.11 Profile Page**

*(Screenshot: User profile information with change password section)*

---

**10.12 Android App – Login & Records**

*(Screenshot: MediLocker Android app login screen and records list view)*

---

**10.13 NFC Card — Reading Emergency Data**

*(Screenshot: Android NFC screen showing "Tap card to read" prompt and emergency data display after tap)*

---

**10.14 NFC Card — Writing Emergency Data (Doctor/Admin)**

*(Screenshot: Emergency data form with patient fields and "Tap Card to Write" button)*

---

## Conclusion and Future Scope

### Conclusion

This project successfully demonstrates a revolutionary approach to healthcare data management by bridging the physical and digital worlds through NFC smart card integration. At its core, MediLocker addresses the most critical flaw in modern EHR systems—accessibility during emergencies—by enabling first responders to instantly retrieve life-saving medical data with a simple card tap on any smartphone, requiring zero app installation, internet connectivity, or patient consciousness. This physical innovation is backed by a highly secure, patient-centric digital infrastructure that empowers individuals to completely control their medical records through a bidirectional access workflow. To guarantee uncompromising security, the system leverages a Hyperledger Fabric blockchain audit trail to provide mathematically tamper-proof logging of all interactions. By combining this transformative, life-saving NFC hardware with robust access controls, QR-based emergency sharing, and cost-effective cloud deployment, MediLocker delivers a profoundly impactful digital healthcare solution designed to excel precisely when seconds matter most.

### Future Scope

The future scope of MediLocker involves several key enhancements to broaden its utility and interoperability. A primary goal is to implement HL7 FHIR standard APIs to ensure seamless interoperability with other healthcare systems. To further bolster security, multi-factor authentication, including authenticator app support and biometric verification, will be integrated into the mobile app. The system will also look to incorporate AI-powered analytics to provide machine learning-driven predictive health insights and anomaly detection in access patterns. Additionally, expanding the platform's capabilities to include telemedicine integration will allow for video consultations directly within patient records. Further development efforts will include creating a native iOS companion application using Swift/SwiftUI, supporting DICOM medical imaging formats (such as X-ray, CT, and MRI) with an integrated web-based viewer, and introducing an offline progressive web app mode for low-connectivity environments. Finally, multi-language support will be added to facilitate internationalization and broader global deployment.

---

## References

[1] P. C. Tang et al., "Personal Health Records: Definitions, Benefits, and Strategies for Overcoming Barriers to Adoption," *JAMIA*, vol. 13, no. 2, pp. 121–126, 2006.

[2] KLAS Research, "US Hospital EMR Market Share 2023," Healthcare IT News, 2023.

[3] A. Azaria et al., "MedRec: Using Blockchain for Medical Data Access and Permission Management," *2nd Int. Conf. on Open and Big Data*, IEEE, pp. 25–30, 2016.

[4] K. N. Griggs et al., "Healthcare Blockchain System Using Smart Contracts for Secure Automated Remote Patient Monitoring," *Journal of Medical Systems*, vol. 42, 2018.

[5] M. Jones et al., "JSON Web Token (JWT)," IETF RFC 7519, 2015.

[6] NIST, "Digital Identity Guidelines," SP 800-63B, 2017.

[7] HIPAA, "Standards for Privacy of Individually Identifiable Health Information," 45 CFR Parts 160 and 164, 2013.

[8] M. Mettler, "Blockchain Technology in Healthcare," *IEEE 18th Int. Conf. on e-Health Networking*, pp. 1–3, 2016.

[9] HL7 International, "FHIR Release 4 Specification," http://hl7.org/fhir/, 2019.

[10] Grand View Research, "Electronic Health Records Market Size Report, 2023–2030," 2023.

[11] MongoDB Inc., "MongoDB Security Architecture White Paper," 2020.

[12] Cloudflare, "Introducing R2 Storage: Zero Egress Fees," 2021.

[13] S. Angraal et al., "Blockchain Technology: Applications in Health Care," *Circulation: Cardiovascular Quality and Outcomes*, vol. 10, no. 9, 2017.

[14] T. McGhin et al., "Blockchain in Healthcare — A Scoping Review," *Int. Journal of Medical Informatics*, vol. 134, 2020.

[15] Hyperledger Foundation, "Hyperledger Fabric Documentation v2.5," https://hyperledger-fabric.readthedocs.io/, 2024.

[16] National Health Authority, "Ayushman Bharat Digital Mission (ABDM) — Building India's Digital Health Ecosystem," https://abdm.gov.in/, 2024.

[17] Practo Technologies, "Practo Ray — ABDM-Compliant Practice Management Software," https://www.practo.com/, 2024.

[18] Eka Care, "AI-Powered Clinical Documentation and ABDM-Integrated EHR Platform," https://www.eka.care/, 2024.

[19] R. Chauhan et al., "Khushi Baby: NFC-Enabled Wearable for Maternal and Child Health Tracking in Rural India," *MIT Media Lab*, 2016.

[20] NFC Forum, "NFC Data Exchange Format (NDEF) Technical Specification," https://nfc-forum.org/, 2023.

[21] NXP Semiconductors, "MIFARE DESFire EV1 — Contactless Multi-Application Smart Card IC," Product Data Sheet, 2020.

---

*Document prepared as part of the final year project submission for the Bachelor of Engineering program.*
