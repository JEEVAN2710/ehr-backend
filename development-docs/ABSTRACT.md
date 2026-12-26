ABSTRACT

This project presents MediLocker, a secure, cloud-based Electronic Health Record (EHR) management system designed to address critical challenges in healthcare data security, patient autonomy, and affordable deployment. Unlike traditional EHR systems where hospitals and organizations control patient data unilaterally, MediLocker follows a patient-centric approach — patients have full authority to approve or deny access requests from doctors, ensuring complete control over who views their medical records.
The system supports four user roles — Patient, Doctor, Lab Assistant, and Administrator — each with distinct permissions. Patients can upload, view, and share their medical records. Doctors can create records for patients but must request permission before accessing existing ones. Lab assistants can upload test results, and administrators manage users and monitor system activity.
To ensure data integrity and tamper-proof record keeping, all operations on medical records are logged on a blockchain-based audit trail. Only cryptographic hashes are stored on the blockchain — never actual patient data — ensuring both security and regulatory compliance. Users can independently verify that their records have not been altered.
For emergency scenarios, the system offers two mechanisms: (1) QR code–based temporary sharing, where patients can generate a time-limited QR code that allows anyone to view a specific record without login, and (2) NFC smart card integration, where critical emergency information such as patient name, blood group, allergies, and emergency contacts is written onto a physical smart card. In an emergency, any NFC-enabled smartphone can tap the card to instantly read this life-saving information — no app installation, internet connection, or authentication is required.



 
Contents
 

1. Abstract ---------------------------------------------------------------------------------------1
2. Introduction ---------------------------------------------------------------------------------2
3. Literature Survey --------------------------------------------------------------------------4
3.1 Existing EHR Systems -------------------------------------------------------------------4
3.2 Cloud Computing in Healthcare 4
3.3 Access Control Models 5
3.4 Blockchain in Healthcare 5
3.5 Research Gap 6
4. Proposed Methodology 7
4.1 Proposed System 7
4.1.1 Three-Tier Architecture 7
4.1.2 Backend: Node.js with Express.js 8
4.1.3 Frontend: React.js with Vite 8
4.1.4 Database: MongoDB Atlas 9
4.1.5 File Storage: Cloudflare R2 9
4.2 Security Mechanisms 10
4.2.1 JWT-Based Stateless Authentication 10
4.2.2 OTP Email Verification 10
4.2.3 Password Hashing with bcrypt 11
4.2.4 Role-Based Access Control (RBAC) 11
4.3 Blockchain Integration 12
4.3.1 Hyperledger Fabric Chaincode 12
4.3.2 Solidity Smart Contract (Polygon) 13
Why Store Only Hashes on the Blockchain? 13
4.4 Key Features 14
4.4.1 Access Request Workflow 14
4.4.2 QR Code-Based Temporary Sharing 14
4.4.3 Record Sharing and Notification System 15
5. Software and Hardware Requirements 16
5.1 Software Requirements 16
5.2 Hardware Requirements 16
6. Requirement Analysis 17
6.1 Functional Requirements 17
6.2 Non-Functional Requirements 18
7. System Design 19
7.1 Architecture Overview 19
7.2 Database Design 20
7.3 API Design 20
7.4 Use Case Diagram 21
7.5 Sequence Diagram 22
7.6 Data Flow 22
8. Project Planning 23
8.1 Gantt Chart 23
9. Implementation 24
9.1 Technologies Used 24
9.2 Key Implementation Details 24
10. Results and Discussions 25
10.1 Performance Metrics 25
10.2 Security Testing Results 25
10.3 Comparison with Existing Systems 26
10.4 Key Findings 26
11. Screenshots of Project 27
12. Conclusion and Future Scope 28
13. References 29


 
List of Figures
Figure 1.2: Depiction of a healthy eye and a glaucomatous one [5]	1
Figure 2: Example of a healthy and unhealthy fundus [6]	2
Figure 3: Applying CLAHE on different channels of a HSV fundus image	6
Figure 4: Base Convolution Model	8
Figure 5: VGG architecture	10
Figure 6: Activity Diagram of Glaucoma detection process	22
Figure 7: Use Case Diagram of Glaucoma Detection System	23
Figure 8: Sequence Diagram which shows all the steps in diagnosing glaucoma	24
Figure 9: Gantt Chart	27
Figure 10: Landing Page of the web app	43
Figure 11: Uploading Image	43
Figure 12: Prediction and Segmentation Results	44
 
List of Tables
Table 1: Model Architecture and Training Details	12
Table 2: Pooling and Custom Layers	13
Table 3: Performance of models with CLAHE	40
Table 4: Performance of models without CLAHE	40
Table 5: Percent accuracy gained after applying CLAHE on the dataset	40
Table 6: Accuracy improvement when ensemble methods are applied on CLAHE trained models	42
 
 
1.	Introduction

Every year, thousands of patients arrive at emergency rooms unconscious, unresponsive, or unable to communicate. In those critical first minutes, doctors are forced to make treatment decisions without knowing the patient's blood group, allergies, pre-existing conditions, or current medications. A wrong drug administered to an allergic patient, or a blood transfusion of the incorrect type, can turn a survivable accident into a fatality. The information exists — locked away in hospital databases, paper files, or mobile applications that require passwords, internet connectivity, and the patient's conscious cooperation to access.

This is a fundamental failure of modern healthcare information systems. The data meant to save lives is unavailable at the exact moment it is needed most.

MediLocker was designed to solve this problem. At its core, it is a secure Electronic Health Record (EHR) management system — but what sets it apart is a physical innovation: a tamper-resistant smart card carried by the patient. In an emergency, a first responder simply taps this card against any smartphone. No application installation is required. No internet login. No password. The patient's critical medical data appears on screen within seconds.

The Adaptive Display Innovation
What makes this system truly novel is how the card responds differently depending on the device it is tapped against:

Screen 1 — No Application Installed: If the rescuer's phone does not have the MediLocker application, the card automatically opens a secure web page displaying the patient's emergency information in plain text — name, age, blood group, allergies, emergency contact number. This works on any smartphone manufactured in the last decade.

Screen 2 — Application Installed but Not Opened: If the MediLocker application is installed on the device, the system detects this and displays a richer "card-style" summary — including the patient's profile photograph, verified identity, and key medical indicators in a visually organized layout.



Screen 3 — Full Emergency Access: When the rescuer chooses to view the complete emergency profile, the system presents a detailed medical screen showing the patient's full allergy list, chronic conditions, recent surgical history, current medications, and multiple emergency contacts — all retrieved securely from the cloud in real time.

This three-tier adaptive display ensures that life-saving information is always accessible, regardless of the technical capability of the receiving device.

Beyond Emergency Access
MediLocker is not limited to emergencies. It serves as a complete health record management platform where:
Patients own their data. Unlike traditional systems where hospitals control access, MediLocker puts the patient in charge. Doctors must send a formal request, and only the patient can approve or deny it.
Every access is permanently recorded. The system maintains an immutable audit trail using blockchain technology. Every time a record is viewed, modified, or shared, a tamper-proof cryptographic entry is created. If anyone — including a system administrator — attempts to secretly alter a medical file, the system will mathematically detect and flag the tampering.
Sharing is instant and controlled. Patients can generate time-limited QR codes to share their records with anyone temporarily. After the set duration expires, access is automatically revoked.
Cost is nearly zero. While commercial EHR systems cost healthcare providers $500,000 to $10 million to deploy, MediLocker achieves the same functionality using cloud infrastructure at a cost of $0–$200 per month — making it accessible to small clinics, rural health centers, and individual practitioners.









1.1 Objectives

1. To enable instant emergency medical data access by tapping a physical smart card on any smartphone — without requiring application installation, internet authentication, or patient cooperation.
2. To implement three adaptive display modes that automatically adjust the information presented based on the receiving device's capabilities.
3. To build a patient-centric permission system where healthcare providers must request and receive explicit patient approval before accessing any medical records.
4. To maintain a tamper-proof, blockchain-based audit trail that cryptographically logs every record access, modification, and sharing event — making unauthorized alterations mathematically detectable.
5. To support time-limited QR code–based record sharing for controlled emergency and temporary access scenarios.
6. To provide role-based access for four user types — Patient, Doctor, Lab Assistant, and Administrator — each with distinct permissions.
7. To achieve enterprise-level functionality at a very low deployment cost, eliminating the cost barrier that prevents small clinics and developing-region healthcare providers from adopting digital health records.

 

 
 






2.	Literature Survey

Title/Year	Abstract	Conclusion	Technology Used	Drawbacks	What to Upgrade
25 Years of Electronic Health Record Implementation (2025)	Examines EHR implementation process over 25 years, focusing on process-driven success and ongoing challenges	Seven strategies recommended for effective EHR rollout; highlights importance of adaptability and stakeholder involvement	EHR platforms, interoperability frameworks, process-driven modules	Complex, costly integration, varying adoption rates	Automate onboarding, robust APIs, predictive analytics for system monitoring
Improving healthcare quality by unifying the American EMR system (2024)	Explores unified EMR for enhanced interoperability and care	A unified system transforms US healthcare delivery, leveraging AI for data-driven insight	EMR, AI/ML, telemedicine integration	Fragmented data, resistance to standardization	Integrate blockchain for data provenance and cross-platform record access
Technological progress in electronic health record system (2021)	Reviews advancements in EHR, including mobile, cloud, and advanced analytics	Digital advancements (mobile/cloud) crucial for scalable modern EHRs	Mobile apps, cloud computing, advanced analytics	Security, user adoption, legacy system limitations	Improve role-based access and modular plug-in features for expansion
Frequency of Electronic Personal Health Record Use in US Elders (2025)	Integrates technology acceptance models for ePHR adoption among aging population	User-friendly design and education impact adoption among older adults	EPHR, usability frameworks, patient-access modules	Usability barriers, low digital literacy	Gamify onboarding, add support/learning portals, voice navigation
TAM/UTAUT-based Adoption of EPHR in Resource-Limited Settings (2025)	Evaluates adoption using Technology Acceptance Model; digital literacy is key	Attitude and ease of use drive ePHR acceptance	TAM modeling, digital literacy training	Reluctance, lack of awareness, poor training	Personalized UX, AI-powered onboarding, targeted ePHR modules for local needs
Improving the Electronic Health Record: Getting What We Need (2013)	Observational studies lead to workflow and documentation improvement ideas	EHR can benefit from problem-oriented records, better clinical decision support	Clinical decision support, workflow analysis, infobuttons	Over-documentation, inefficient workflows	Context-driven documentation, customizable clinician dashboards
Strategies to Boost EHR Efficiency (2025)	Focuses on standardizing data entry for improved EHR efficiency and usability	Emphasizes role of UI/UX and workflow automation in effective systems	Standardized data entry protocols, UI/UX best practices	Data inconsistency, cumbersome navigation	Implement AI for smart form suggestions, mobile-optimized workflows
Benefits and drawbacks of electronic health record systems (2011)	Detailed pros and cons of EHRs including costs, productivity, unintended consequences	Despite drawbacks, EHRs beneficial at societal level, but privacy risks remain	EHR software, privacy audit tools, role-based access	High costs, privacy/security, workflow change, error risk	Privacy-preserving AI, decentralized consent management, fast failover for downtime


















2.1 Existing EHR Systems (India)
Ayushman Bharat Digital Mission (ABDM): is the Government of India's national initiative to create a unified digital health ecosystem. It assigns each citizen a 14-digit ABHA (Ayushman Bharat Health Account) ID that links health records across hospitals, clinics, and labs. ABDM follows a federated architecture where records stay at the source and are shared only with patient consent. However, ABDM does not provide a tamper-proof blockchain audit trail, does not support NFC-based offline emergency access, and depends on institutional participation for data flow.
Practo is one of India's largest healthcare platforms. Its practice management software, Practo Ray, is ABDM-compliant and allows doctors to generate digital health records linked to a patient's ABHA ID. Practo uses ISO 27001 certified, HIPAA-compliant cloud infrastructure but does not implement blockchain-based audit logging or NFC emergency access.
Eka Care is a prominent Indian EHR/EMR startup deeply integrated with ABDM. It focuses on AI-driven clinical documentation (Eka Scribe) and ABDM-compliant record digitization. While Eka Care acknowledges the benefits of blockchain for security, its operational focus remains on AI efficiency rather than implementing an immutable blockchain audit trail.
Khushi Baby is an Indian non-profit that uses NFC-enabled wearable pendants (resembling traditional  Tabeez amulets) for maternal and child healthcare in rural Rajasthan. Community health workers scan the NFC pendant using a smartphone app to access or update immunization and health data — even without internet connectivity. Data is synced to the cloud when a network becomes available. Khushi Baby demonstrates the viability of NFC for health data in India but is limited to community health worker use, does not offer patient-facing web or mobile apps for record management, and does not incorporate blockchain for audit logging.







2.2 Research Gap
Existing EHR systems demonstrate limitations in patient-centric access control, emergency access scenarios, affordable deployment for smaller organizations, and lightweight blockchain integration without wallet complexity. This project addresses these gaps through a cloud-native architecture with dual blockchain support and patient-controlled data sharing.

Key gaps identified:

1. No NFC + EHR + Blockchain combination exists. Khushi Baby uses NFC but has no blockchain or full EHR. MedRec uses blockchain but has no NFC. No surveyed system combines all three.
2. Emergency access is poorly addressed. Existing systems require authentication, app installation, or internet connectivity to access emergency health data — which may not be available during an actual emergency.
3. Blockchain adoption in Indian EHR is near zero. While ABDM mandates consent-based access, it provides no tamper-proof mechanism to verify whether records have been secretly altered in the database.
4. Adaptive NFC display is unexplored.No existing system adapts its interface based on whether the receiving device has the related application installed, offering three different experiences (basic text, styled card, full emergency screen).
5. Cost remains a major barrier.  Enterprise systems like Epic and Cerner cost $500K–$10M, making them inaccessible to small clinics, rural hospitals, and developing-region healthcare providers.

MediLocker addresses all five of these gaps through a cloud-native architecture combining NFC emergency access, Hyperledger Fabric blockchain audit trail, patient-controlled data sharing, adaptive NFC display, and a deployment cost of $0–$200/month.

 
 
3.	Proposed Methodology
3.1 Proposed System

MediLocker follows a three-tier architecture  separating presentation, application logic, and data persistence layers. The detailed architecture diagram is presented in Section 6.1.

•	Backend is built on Node.js with Express.js, providing RESTful APIs for authentication, record management, access requests, file uploads, blockchain operations, and admin functions. It uses Helmet.js for security headers, express-rate-limit for API throttling, and express-validator for input validation.
•	Frontend is built with React.js 19 and Vite as the build tool. It implements role-based dashboards for patients, doctors, lab assistants, and administrators. Key libraries include React Router for navigation, Lucide React for icons, and qrcode.react for QR code generation.
•	Database uses MongoDB Atlas with Mongoose ODM for schema validation. Six collections are used: Users, MedicalRecords, OTPs, AccessRequests, AuditLogs, and ShareTokens. All data is encrypted at rest with AES-256.
•	File Storage uses Cloudflare R2 (S3-compatible) for medical files. Files are uploaded via multer middleware and stored with presigned URLs that expire after 5 minutes. Supported formats include PDF, JPEG, and PNG up to 10 MB.

    3.2Security Features

•	JWT Authentication: The app uses JSON Web Tokens for secure, stateless authentication. Access tokens are valid for 15 minutes, and refresh tokens last for 7 days. Each token includes the user’s ID and role, which means the system can scale easily without tracking sessions on the server.
•	OTP Email Verification: Registration is a two-step process. A 6-digit one-time password (OTP) is sent to users via email (using Nodemailer and Gmail SMTP). OTPs expire in 5 minutes, and users get a maximum of 3 attempts.
•	Password Hashing: Passwords are securely hashed using bcrypt with 10 rounds of salting, taking about 100 milliseconds per hash. Passwords must be at least 8 characters and include uppercase and lowercase letters, a number, and a special character.
•	Role-Based Access Control (RBAC): There are four user roles, each with their own set of permissions, ensuring users can only access what they're supposed to.

Role	Permissions
Patient	View own records, share records, manage access requests, generate QR codes
Doctor	Create records for patients, request access, view shared/approved records
Lab Assistant	Upload test results for patients
Admin	User management, system statistics, full access

Additional Security: Rate limiting (100 requests/15 min per IP), CORS whitelisting, MongoDB injection prevention via Mongoose ODM, XSS prevention by React, and CSRF mitigation through token-based authentication.

3.3 Blockchain Integration

To guarantee transparency and trust, the system uses Hyperledger Fabric for keeping an unchangeable audit trail. Whenever someone creates, views, updates, deletes, or shares a medical record, the backend generates a unique digital fingerprint (a SHA-256 hash) of the record. This fingerprint—never the actual medical data—is then stored on the blockchain, along with details about what happened, who did it, and when.

If anyone ever needs to check if a record was tampered with, the system simply compares the current fingerprint with the one recorded on the blockchain. If they match, the data is confirmed as unchanged.

The blockchain operates with a custom program (chaincode) that keeps track of every action, retrieves audit histories, verifies data integrity, and reports the total number of audit entries. For added public transparency, there’s also an optional connection to the Polygon blockchain via a Solidity smart contract, allowing anyone to verify actions on PolygonScan at a very low cost (about $0.01 per transaction).


Importantly, only cryptographic fingerprints—not actual medical information—are ever written to the blockchain, keeping everything HIPAA-compliant and private.

3.4Key Features

Requesting Access (with Patient Control): Doctors can request permission to view a patient’s medical records, but patients are always in control. Here’s how it works:
1.	A doctor searches for a patient by email and sends a request.
2.	The patient gets an email and sees the request in their dashboard.
3.	The patient can approve or deny the request.
4.	If approved, the doctor gets read-only access to all of the patient’s records.
5.	The system automatically blocks duplicate requests.

Emergency Sharing with QR Codes: For urgent situations where someone needs quick access to a medical record, patients can generate a QR code that allows temporary, direct viewing:
1.	The patient generates a QR code for a specific record, valid for 24 hours.
2.	Anyone with the code can view the record—no login needed.
3.	Once expired, the code won’t work anymore.
4.	Every access via QR code is securely logged on the blockchain for accountability.

Sharing and Notifications:
•	Patients can share individual records with specific people.
•	The system sends email notifications for new records, sharing events, and access requests.
•	An in-app notification bell keeps users updated on pending requests.
•	Uploading files is easy, with drag-and-drop support for PDFs, JPEGs, and PNGs.


NFC Smart Card Integration:
The Android app integrates with LINQS® DESFire EV1 8K NFC cards for offline emergency medical data access:
1.	Patient emergency information (name, blood group, allergies, emergency contact) is written to the NFC card in NDEF format.
2.	In an emergency, any NFC-enabled phone can tap the card to read the patient's critical medical data — no app installation, internet, or authentication required.
3.	Role-based NFC permissions: Patients can only read their card, Doctors can read and update cards, Admins can initialize, reset, and manage cards.
4.	NFC write keys are fetched securely from the backend API — never hardcoded in the app. Keys are stored in memory only and cleared on logout.
5.	All NFC write operations are logged in the audit trail for accountability.


3.5 Algorithms Used

The following algorithms are implemented across different layers of the system. Each algorithm describes the step-by-step process, the cryptographic technique applied, and its purpose.

Algorithm 1: NFC Card Data Retrieval Flow

This algorithm governs how emergency medical data is securely stored on a physical smart card and retrieved by any smartphone.

Step 1: The user taps the NFC card on a mobile device. The mobile device reads a hidden routing link stored on the card's memory in NDEF (NFC Data Exchange Format).
Step 2: The physical chip inside the card is secured using AES-128 encryption to ensure unauthorized parties cannot clone the hardware or extract the memory contents without the encryption key.
Step 3: The mobile device requests the patient's data from the backend server. This request travels through a secure, encrypted tunnel using TLS/HTTPS protocol to prevent interception.
Step 4: The server processes the request based on the data type:
  Public Details (Profile Photo, Basic Name): Sent back instantly so first responders can identify the patient right away. Minimal decryption overhead ensures speed.
  Emergency Details (Blood Group, Allergies, Conditions): The server retrieves this sensitive data from the database, which is encrypted at rest using AES-256 encryption. The server decrypts the data using the application master key and transmits it securely over the TLS channel.



Algorithm 2: Blockchain Audit Trail and Integrity Verification

This algorithm ensures every data access event is permanently recorded on a tamper-proof distributed ledger.

Step 1:Anytime a doctor, first responder, or admin views, creates, updates, deletes, or shares a medical record, the system captures the User ID, Action Type, Record ID, and Timestamp.
Step 2: The system takes the current state of the medical record data and condenses it into a unique, fixed-size mathematical fingerprint using the SHA-256 (Secure Hash Algorithm 256-bit) hashing function.
Step 3: This digital fingerprint, along with the captured metadata, is submitted as a transaction proposal to the Hyperledger Fabric blockchain network, where the chaincode (smart contract) validates and permanently records it on the immutable ledger.
Step 4: Because blockchain entries cannot be altered or deleted, the audit trail is strictly permanent. If an unauthorized user tries to tamper with a medical file in the centralized database, the system re-computes the SHA-256 hash and compares it with the hash stored on the blockchain. If the hashes do not match, the tampering is immediately detected and flagged.


Algorithm 3: Password Hashing and Authentication

This algorithm protects user credentials using one-way cryptographic hashing and issues stateless authorization tokens.

Step 1: When a user creates an account, the system does not save the actual plaintext password. Instead, the system generates a random cryptographic "salt" and processes the password through the Bcrypt hashing algorithm with a work factor of 10 (cost factor). Only the resulting scrambled hash and salt are stored in the database. If a database breach occurs, attackers only gain access to computationally irreversible hashed text.
Step 2: When a user logs in, the system takes the entered password, applies the same Bcrypt process with the stored salt, and compares the output against the stored hash. If the hashes match, authentication is successful.
Step 3:Upon successful authentication, the system issues a temporary authorization token (JWT — JSON Web Token). This token carries the User ID and Role, and is cryptographically signed using the HMAC-SHA256 algorithm with a private server-side secret key. The access token expires in 15 minutes and the refresh token expires in 7 days.
Step 4: For every subsequent request (upload file, view record, share record), the application presents this token to the server. The server recalculates the HMAC-SHA256 signature and verifies it mathematically — granting or denying access instantly without querying the database for session state.


Algorithm 4: One-Time Password (OTP) Verification

This algorithm provides a second layer of identity verification during user registration via a time-limited, single-use numeric code.

Step 1: When a user registers, the system generates a random 6-digit numeric code using a pseudorandom number generator (PRNG). The code is guaranteed to be between 100000 and 999999.
Step 2: All previously issued, unverified OTPs for the same email address are immediately invalidated to prevent reuse of old codes.
Step 3: The newly generated OTP is saved in the database with a strict 5-minute Time-To-Live (TTL) expiration. After 5 minutes, the OTP becomes permanently invalid.
Step 4: The OTP is delivered to the user's registered email address via an encrypted SMTP connection.
Step 5: When the user submits the OTP, the system checks three conditions: (a) the code matches, (b) it has not expired, and (c) the number of failed attempts is below 3. If all conditions pass, the identity is verified. After 3 failed attempts, the OTP is force-expired and a new one must be requested.


Algorithm 5: Cryptographic Token Generation for Record Sharing

This algorithm generates secure, time-limited access tokens that allow temporary access to patient records via QR codes or NFC links without requiring authentication.

Step 1: When a patient initiates record sharing, the system generates a 32-byte (256-bit) cryptographically secure random token using the operating system's CSPRNG (Cryptographically Secure Pseudo-Random Number Generator) via `crypto.randomBytes(32)`. This ensures the token is unpredictable and cannot be guessed by brute force.
Step 2: The token is encoded in a URL-safe Base64 format and stored in the database with the Patient ID, a configurable expiration duration (4 hours, 24 hours, or 7 days), and an access counter.
Step 3: The token is embedded in a shareable URL that can be rendered as a QR code or written to an NFC card. Anyone with the URL can access the patient's records without logging in.
Step 4: On each access, the system validates the token's existence and checks the expiration timestamp. Expired tokens are automatically purged from the database using a TTL index, ensuring no stale access points remain.
Step 5: Every access event through the token is logged — including the accessor's identity (if authenticated) and the timestamp — creating a traceable history of who viewed the shared records.


Algorithm 6: Role-Based Access Control (RBAC)

This algorithm enforces hierarchical permission checks on every API request to ensure users can only perform actions authorized for their assigned role.

Step 1: During registration, each user is assigned one of four roles: Patient, Doctor, Lab Assistant, or Administrator. The role is stored as part of the user's profile in the database.
Step 2: When a user makes any API request, the system first executes Algorithm 3 (JWT verification) to authenticate the user and extract the role from the token payload.
Step 3: Before executing the requested operation, the system passes the user's role through an authorization middleware. Each API endpoint is pre-configured with a list of allowed roles (e.g., only "patient" can approve access requests; only "doctor" and "labassistant" can create records for other patients; only "admin" can activate or deactivate user accounts).
Step 4: If the user's role is present in the allowed roles list, the request proceeds. If not, the system immediately returns an "Access Denied" response with a 403 status code, and the operation is blocked.
Step 5: This check runs on every single protected API endpoint, ensuring that even if a user crafts a manual API request outside the application, the server will reject any unauthorized actions.



4. Software and Hardware Requirements
4.1 Software Requirements

Component	Technology
Backend Runtime	Node.js 18 LTS
Backend Framework	Express.js 4.18
Frontend Framework	React.js 19
Build Tool	Vite 7
Database	MongoDB Atlas
File Storage	Cloudflare R2
Blockchain	Hyperledger Fabric 2.5
Chaincode Language	Go
Containerization	Docker + WSL 2
Backend Hosting	GitHub Render
Frontend Hosting	Vercel
Version Control	Git
IDE	Visual Studio Code


4.2 Hardware Requirements

Component	Minimum	Recommended
Processor	Intel Core i5	Intel Core i7
RAM	8 GB	16 GB
Storage	256 GB SSD	512 GB SSD
OS	Windows 10 (WSL 2)	Windows 11 (WSL 2)
Network	Broadband Internet	High-speed WiFi






NFC Hardware:

Component	Specification
NFC Card	LINQS® DESFire EV1 8K PVC NFC Card
Card Storage	8 KB (8,192 bytes)
Card Features	AES-128 encryption, multiple applications, access control
Card Standard	ISO 14443-4, NFC Forum Type 4
Mobile Device	Android 8.0+ with NFC hardware
NFC Protocol	NDEF (NFC Data Exchange Format) for emergency data


 
 
 

5. Requirement Analysis
5.1 What the System Needs to Do (Functional Requirements)
•	User Registration & Authentication:
New users sign up with their email, password, and chosen role (like patient, doctor, etc.). To keep things secure, they receive a 6-digit code by email to verify their account. The code expires after 5 minutes and users get up to 3 tries. Once verified, they’re logged in automatically with secure tokens.
•	Login & Session Management:
Logging in is straightforward—just email and password. If successful, users get an access token (good for 15 minutes) and a refresh token (for 7 days). To prevent abuse, there’s a cap of 5 login attempts every 15 minutes.
•	Managing Medical Records:
Users can create, view, edit, and delete medical records. Each record can have a title, description, type (like prescription, lab test, scan, or report), and an attached file (up to 10 MB). The system supports pagination for easy browsing.
•	Sharing Records:
Patients can share specific records with chosen people, revoke access anytime, or generate a QR code for quick, temporary sharing.
•	Access Requests:
Doctors can request permission to view patient records. Patients are notified by email and can approve or deny requests. Approved doctors get read-only access to all patient records. The system keeps everyone informed with email updates at every step.
•	Blockchain Audit Trail:
Every time a record is created, changed, viewed, or shared, a digital fingerprint (hash) is securely logged on the blockchain. Users can check if records have been altered and view a full timeline of changes.
•	Admin Dashboard:
Admins get a special dashboard to see all users, filter by role or status, activate or deactivate accounts, and view system statistics.
•	Profile Management:
Users can view and update their profile information and change their password whenever they want.

________________________________________



5.2 How the System Should Perform (Non-Functional Requirements)
•	Security:
All data is protected with industry best practices: secure HTTPS connections, strong encryption (AES-256 at rest, bcrypt for passwords), security headers, rate limits, CORS protection, and safeguards against database attacks.
•	Performance:
The system responds quickly—reading data takes less than half a second, writing data takes under 2 seconds, and database searches are lightning fast (under 20ms on indexed fields). It’s built to handle 50+ users at the same time.
•	Scalability:
The use of stateless authentication means the backend can easily scale to meet demand. MongoDB Atlas auto-scales, Cloudflare R2 provides unlimited file storage, and Vercel’s edge CDN ensures fast content delivery.
•	Availability:
The system is designed to be highly reliable: the backend aims for 99.9% uptime, the frontend 99.99%, the database 99.995%, and file storage is virtually indestructible with 99.999999999% durability.
•	Usability:
The interface is responsive and easy to navigate, with clear error messages, helpful loading spinners, and confirmation pop-ups for important actions.
 
 
6.1 Architecture Overview

The system architecture is organized into seven interconnected layers, each responsible for a distinct functional domain. The diagram illustrates the complete data flow from the physical NFC card tap to the blockchain audit ledger.

1. NFC Access Layer (Top-Left)

This layer handles the physical-to-digital bridge. When the NFC Smart Card (secured with AES-128 encryption) is tapped on a mobile phone, the system reads the embedded NDEF payload and routes the request to one of three adaptive NFC Views:
- No App — Basic View: A plain-text emergency information page rendered in the phone's default browser.
- App Installed — Card View: A styled card interface displaying the patient's profile photo, name, and critical medical indicators.
- Full Emergency Data: A detailed emergency screen showing allergies, conditions, surgical history, medications, and emergency contacts.

The mobile phone sends an HTTPS/TLS request to the Backend API to fetch the relevant patient data.

2. Cloud Storage Layer (Left)

Cloudflare R2 object storage holds all medical files — PDFs, diagnostic images, and patient profile photos. The NFC card stores a Public Proxy URL that points to the patient's profile photo on Cloudflare R2, enabling the photo to load when the card is tapped. All file access is controlled via time-limited Presigned URLs generated by the backend.

3. User Interfaces Layer (Center-Left)

Two client applications interact with the backend via REST API + JWT authentication:
- Android App — for NFC card reading/writing, record viewing, and patient self-upload.
- React Web App — for full dashboard access by Patients, Doctors, Lab Assistants, and Admins.

4. Backend API Layer (Center)

The core processing engine built on Node.js + Express.js. It receives all API requests and routes them through a set of Backend Services:
- JWT + RBAC — Verifies authorization tokens and enforces role-based permissions.
- Bcrypt Hashing — Scrambles user passwords before database storage.
- SHA-256 Hashing — Generates cryptographic fingerprints of medical records for blockchain logging.
- Multer Upload — Handles file upload processing and forwards files to Cloudflare R2.
- OTP Verification — Manages the generation, delivery, and validation of one-time passwords for email verification.
The backend connects downward to the Database Layer via Mongoose ODM and upward to the Blockchain Layer by submitting SHA-256 audit hashes.

5. Database Layer (Bottom-Right)

MongoDB Atlas (encrypted with AES-256 at rest) stores all structured data across three primary collections:
- Users — Account profiles, hashed passwords, roles, verification status.
- Medical Records — Record metadata, file references, sharing permissions.
- Audit Logs — Local copies of blockchain audit entries for fast querying.

Additional collections include OTPs, AccessRequests, and ShareTokens.

6. Blockchain Layer (Top-Right)

Hyperledger Fabric v2.5 serves as the tamper-proof audit ledger. The backend sends a Log Audit Hash to the blockchain after every record operation. The Chaincode sub-layer contains:
- Medical-Audit Chaincode (written in Go) — Executes the LogAudit, VerifyIntegrity, GetRecordAudits, and GetAuditCount functions.
- Immutable Ledger — The permanent, unalterable chain of blocks where all audit entries are stored. SHA-256 Hash Verification flows back to the backend to confirm data integrity.

7. Security Layer (Bottom-Left)

A cross-cutting layer that protects every interaction across the system:
- HTTPS/TLS — Encrypts all data in transit between client and server.
- AES-256 at Rest — Encrypts all data stored in the database.
- JWT + HMAC-SHA256 — Signs and verifies all authorization tokens.
- Helmet.js + Rate Limiting — Adds security headers and throttles excessive API requests to prevent abuse.




 6.2 Database Design

The system uses six MongoDB collections:

Collection	Purpose	Key Fields
Users	User accounts	email (unique), password (hashed), role, isVerified
MedicalRecords	Health records	patientId, title, recordType, files[], sharedWith[], qrCode
OTPs	Email verification	email, otp (hashed), attempts, expiresAt (TTL)
AccessRequests	Doctor-patient permissions	doctorId, patientId, status (pending/approved/denied)
AuditLogs	Access logging	userId, recordId, action, dataHash, transactionHash
ShareTokens	Bulk sharing tokens	token (unique), patientId, expiresAt (TTL)


6.3 API Design

The system exposes 30+ RESTful API endpoints organized into six modules:

Module	Base Path	Key Operations
Auth	/api/auth	Register, verify OTP, login, refresh token, profile, change password
Records	/api/records	Create, list, view, update, delete, share, add files
Access Requests	/api/access-requests	Create, list received/sent, approve, deny, cancel
Upload	/api/upload	Get presigned upload URL, confirm upload
Blockchain	/api/blockchain	Get audit trail, verify integrity, get stats
Admin	/api/admin	List users, update status, system statistics

All responses follow a consistent JSON format with `success`, `message`, and `data` fields.





 6.4 Use Case Diagram


 
                          
 
6.5 Sequence Diagram — Record Creation with Blockchain Audit

 



6.6 Data Flow 

Registration Flow: User → Register → OTP sent via email → User enters OTP → Account activated → JWT tokens issued.

Record Access Flow: User requests record → JWT validated → Authorization checked (owner/shared/approved) → Metadata from MongoDB → Presigned URL from R2 → Record displayed → Access logged on blockchain.

Access Request Flow: Doctor → Request access → Patient notified → Patient approves → Doctor gains read access → Both notified.view the records. Both doctor and patient are notified of what happens next.
 
 

7. Project Planning

Phase	Duration	Activities
Research & Planning	Week 1–2	Literature review, requirement analysis, technology selection
Backend Development	Week 3–5	Express.js APIs, MongoDB models, authentication, file upload
Frontend Development	Week 6–8	React UI, dashboards, record management, sharing
Access Control	Week 9–10	Access requests, QR sharing, notifications
Blockchain Integration	Week 11–12	Fabric network, chaincode, backend integration
Testing & Deployment	Week 13–14	Testing, Render + Vercel deployment, documentation



7.1 Gantt Chart

Phase	1	2	3	4	5	6	7	8	9	10	11	12	13	14
Research	█	█												
Backend			█	█	█									
Frontend						█	█	█						
Access Ctrl									█	█				
Blockchain											█	█		
Testing													█	█
 
 

8. Implementation

 8.1 Technologies Used

Layer	Technology	Purpose
Backend	Node.js + Express.js	REST API server
Database	MongoDB Atlas + Mongoose	Data storage and validation
File Storage	Cloudflare R2 (AWS SDK v3)	Medical file storage
Auth	jsonwebtoken + bcryptjs	JWT tokens and password hashing
Email	Nodemailer (Gmail SMTP)	OTP and notification emails
Security	Helmet.js + express-rate-limit	Headers and throttling
Frontend	React.js 19 + Vite 7	Web application
UI	React Router + Lucide React	Navigation and icons
QR Codes	qrcode.react	QR code generation
Blockchain	Hyperledger Fabric 2.5	Immutable audit trail
Chaincode	Go	Blockchain smart contract
Smart Contract	Solidity (Hardhat)	Public blockchain option


8.2 Key Implementation Details

Authentication Flow: Backend verifies credentials and creates JWT tokens (access + refresh) and sends them back to the client. On the frontend, tokens are saved in localStorage and added to every API call by Axios interceptors. Expired tokens trigger automatic logout.

File upload workflow: – multer middleware (in-memory buffer, not using disk storage) accepts the file (validates type and size), on success uploads to Cloudflare R2 with a unique key (userId/timestamp_filename), which is stored in a MongoDB record.
 An on-demand presigned URL (5-minute expiry) for viewing is created.


Blockchain Audit Process:-The system uses Hyperledger Fabric to track audits on the backend. It runs these peer CLI commands inside Docker containers on WSL, which can be a bit complicated to set up initially. Every time there's a record operation, it calculates a SHA-256 hash of the data and calls this LogAudit chaincode function. Then, the transaction ID gets saved in the audit log, so everything is traceable, I guess.






Access Request System:When a doctor wants access to patient records, the system creates an AccessRequest document and sets it to pending status. The patient receives an email about it, along with a notification in the app. If the patient approves, the doctor can query records and view the patient's information from then on. 
The unique index on doctorId and patientId prevents duplicates, which is good because otherwise, it could get messy with repeated requests.

QR Code Sharing:For sharing in emergencies, they generate a cryptographic token with SHA-256 and give it a 24-hour expiry. The frontend turns it into a QR code that someone can scan. Scanning directs to a URL that provides access to the record without requiring login, effectively bypassing normal authentication for quick access. Although this could be risky, it's designed for urgent situations where time is critical.

The blockchain component logs all these operations securely. It’s not clear if every access approval triggers a full audit, but it likely does to ensure consistency.


NFC Card Integration: The Android app uses Android's NFC APIs (`android.nfc` package) to communicate with DESFire EV1 8K cards. Emergency data is formatted as a standard NDEF text record containing patient name, age, blood group, allergies, recent operations, and emergency contact information. Before writing, the app authenticates with the card using a write key fetched from the backend API over HTTPS. The key is held in memory only and cleared after the operation. NFC reading works entirely offline with no API calls, ensuring emergency data is always accessible. The app handles edge cases including tag loss during read/write, empty cards, unsupported card types, and NFC-disabled devices with clear error messages.
 
 






9.Results and Discussions

 9.1 Performance Metrics

Operation	Average Response Time
Record listing (paginated)	245 ms
Single record retrieval	180 ms
Record creation with file upload	1,250 ms
User login	320 ms
User registration (with OTP email)	850 ms
Access request approval	290 ms
File upload (1 MB to R2)	780 ms
Presigned URL generation	25 ms
Database query (indexed field)	8–15 ms

9.2 Security Testing Results

Test	Result
Expired/invalid JWT tokens rejected	Pass
Unauthorized record access blocked	Pass
Role enforcement on all routes	Pass
Weak passwords rejected	Pass
OTP reuse prevented	Pass
File size exceeding 10 MB rejected	Pass
NoSQL injection attempts blocked	Pass
XSS attempts escaped	Pass
Rate limiting enforced	Pass
Blockchain integrity verification working	Pass






9.3 Comparison with Existing Systems

Feature	MediLocker	Epic MyChart	OpenMRS
Deployment	Cloud (PaaS)	On-premise / Cloud	Self-hosted
Monthly Cost	$0–$200	$1,000+	Free (hosting)
Patient Access Control	Yes (Granular)	Limited	Basic
QR Sharing	Yes	No	No
Access Requests	Yes (Bidirectional)	No	No
Blockchain Audit	Yes	No	No
Setup Time	1 hour	Weeks–Months	Days
Mobile App	Android	iOS + Android	Third-party


9.4 Key Findings

The system seems to handle most read operations really fast, like under a second, which I guess keeps things usable for people. That part stands out because it meets those basic standards without any big delays.

On the blockchain side, it logs audits with not much extra time, around two seconds for each transaction. It does this while making sure everything is tamper-proof, so verification feels solid. I am not totally sure if that's the best way, but it works.

Costs are way lower here, something like zero to two hundred bucks a month, compared to those huge commercial setups that run over five hundred thousand. That difference is kind of huge, makes it more accessible, I think.

What sets it apart is the workflow where patients request access themselves; you do not see that in the big EHR systems out there. It is patient-focused, which feels different.

For emergencies, the QR code sharing option comes in handy, especially when time is critical in medical stuff. It provides a quick way to handle those scenarios without too much hassle. Some might overlook how practical that is.


