# EHR Web Frontend — Complete UI & Architecture Prompt

> **Purpose:** This document provides a comprehensive, screen-by-screen specification of the existing React web frontend for the EHR (Electronic Health Records) application. Use this prompt to **upgrade and redesign the web UI** while preserving all existing functionality, API integrations, and business logic. Every page, component, modal, API call, state variable, and design token is described below.

---

## Table of Contents

1. [Technology Stack](#1-technology-stack)
2. [Design System & Theming](#2-design-system--theming)
3. [Authentication & State Management](#3-authentication--state-management)
4. [Routing & Navigation](#4-routing--navigation)
5. [Layout — DashboardLayout](#5-layout--dashboardlayout)
6. [Reusable Components](#6-reusable-components)
7. [Pages — Auth Screens](#7-pages--auth-screens)
8. [Pages — Dashboards](#8-pages--dashboards)
9. [Pages — Medical Records](#9-pages--medical-records)
10. [Pages — Sharing & Access](#10-pages--sharing--access)
11. [Pages — Admin](#11-pages--admin)
12. [Pages — User Profile](#12-pages--user-profile)
13. [API Service — Full Endpoint Map](#13-api-service--full-endpoint-map)
14. [Utilities & Constants](#14-utilities--constants)
15. [Modals — Complete Reference](#15-modals--complete-reference)
16. [Data Models](#16-data-models)
17. [Security & Token Management](#17-security--token-management)
18. [Web UI Upgrade Guidelines](#18-web-ui-upgrade-guidelines)

---

## 1. Technology Stack

| Layer | Technology |
|-------|-----------|
| Framework | React 18 (Vite build tool) |
| Routing | React Router DOM v6 |
| Icons | Lucide React |
| Date formatting | date-fns (`formatDistanceToNow`) |
| HTTP Client | Fetch API (native) |
| QR Codes | `qrcode.react` (`QRCodeSVG`) |
| State Management | React Context API (`AuthContext`) |
| Styling | CSS Modules (per-component `.css` files) + CSS custom properties |
| Storage | `localStorage` for tokens & user |

---

## 2. Design System & Theming

### CSS Custom Properties (Design Tokens)

The app uses a dark-themed glassmorphism design with CSS variables:

```
--color-primary          (Blue accent)
--color-success          (Green)
--color-warning          (Amber/Yellow)
--color-error / --color-danger  (Red)
--color-info             (Light blue)
--color-text-primary     (White/light)
--color-text-secondary   (Muted gray)
--color-border           (Subtle border)
--color-bg-primary       (Dark background)

--gradient-primary       (Primary gradient)
--gradient-success       (Green gradient)
--gradient-danger        (Red gradient)
--gradient-warning       (Warning gradient)
--gradient-info          (Info gradient)

--spacing-sm / --spacing-md / --spacing-lg / --spacing-xl
--border-radius-sm / --border-radius-md / --border-radius-lg
```

### Design Patterns
- **Glassmorphism:** Cards use a `glass` prop → semi-transparent background with backdrop-blur
- **Animations:** `animate-scaleIn` for modals, spinner animations for loading states
- **Hover effects:** Cards with `hover` prop get scale/shadow transitions
- **Responsive:** Sidebar collapses on mobile with hamburger menu + backdrop overlay
- **Avatars:** User initials (first letter of firstName + lastName) in colored circles

---

## 3. Authentication & State Management

### AuthContext (`src/context/AuthContext.jsx`)

**Provider:** `<AuthProvider>` wraps the entire app.

**State:**
| State | Type | Description |
|-------|------|-------------|
| `user` | Object / null | Current logged-in user data |
| `loading` | boolean | True while checking auth on app load |

**Functions provided via context:**
| Function | Params | Description |
|----------|--------|-------------|
| `login` | `(identifier, password, isPhone?)` | Authenticates user, stores tokens & user in localStorage |
| `register` | `(userData)` | Sends registration data to backend |
| `verifyOtp` | `(email, otp)` | Verifies OTP, stores tokens, sets user |
| `logout` | — | Clears user, tokens, localStorage |
| `updateUser` | `(userData)` | Updates the user object in state and localStorage |

**Auth Initialization Flow:**
1. On mount, check if `accessToken` and `currentUser` exist in localStorage
2. If yes → set `user` state, set `loading = false`
3. If no → set `user = null`, set `loading = false`

**Route Guards:**
- `ProtectedRoute`: If `loading`, show `LoadingSpinner`. If no `user`, redirect to `/login`. Otherwise, wrap children in `DashboardLayout`.
- `PublicRoute`: If user exists, redirect to `/dashboard`. Otherwise, render children.

---

## 4. Routing & Navigation

### Route Table

| Path | Component | Guard | Description |
|------|-----------|-------|-------------|
| `/login` | `Login` | PublicRoute | Login page |
| `/signup` | `Signup` | PublicRoute | Multi-step registration |
| `/dashboard` | `Dashboard` | ProtectedRoute | Role-based dashboard router |
| `/profile` | `Profile` | ProtectedRoute | User profile & settings |
| `/records` | `RecordsList` | ProtectedRoute | Medical records list |
| `/records/create` | `CreateRecord` | ProtectedRoute | Create new medical record |
| `/records/:id` | `ViewRecord` | ProtectedRoute | View single record with blockchain audit |
| `/shared-records` | `AccessRequests` | ProtectedRoute | Shared records & access management |
| `/my-requests` | `AccessRequests` | ProtectedRoute | Same component, doctor view |
| `/users` | `UserManagement` | ProtectedRoute | Admin-only user management |
| `/upload-records` | `UploadRecords` | ProtectedRoute | Patient self-upload (time-limited) |
| `/shared/all/:token` | `SharedRecordsView` | Public | View shared records via QR token |
| `/` | — | — | Redirects to `/dashboard` |

---

## 5. Layout — DashboardLayout

**File:** `src/components/DashboardLayout.jsx`

**Structure:**
```
┌─────────────────────────────────────────────────────┐
│ [Sidebar]          │ [Top Header]                    │
│                    │  [Menu Toggle] ... [User Info]   │
│ [Logo Icon]        ├────────────────────────────────┤
│ "HealthCare EHR"   │                                │
│                    │  [Page Content]                 │
│ [Nav Items]        │  {children}                    │
│  • Dashboard       │                                │
│  • Medical Records │                                │
│  • Shared With(Me) │                                │
│  • User Mgmt*      │                                │
│  • Profile         │                                │
│                    │                                │
│ [Logout Button]    │                                │
└────────────────────┴────────────────────────────────┘
```

**Sidebar Navigation Items (role-filtered):**

| Icon | Label | Path | Visible To |
|------|-------|------|-----------|
| `LayoutDashboard` | Dashboard | `/dashboard` | All roles |
| `FileText` | Medical Records | `/records` | Patient, Doctor, LabAssistant |
| `Share2` | "Shared With" (patient) / "Shared with Me" (others) | `/shared-records` | Patient, Doctor, LabAssistant |
| `Users` | User Management | `/users` | Admin only |
| `User` | Profile | `/profile` | All roles |

**Top Header:**
- Left: Hamburger menu toggle (mobile only)
- Right: User full name + role badge (using `Badge` component) + avatar initials

**Mobile behavior:**
- Sidebar hidden by default, toggled via `sidebarOpen` state
- Overlay backdrop appears when sidebar is open (click to close)
- Close button (`X`) inside sidebar header on mobile

---

## 6. Reusable Components

### 6.1 Button (`src/components/Button.jsx`)

| Prop | Type | Default | Values |
|------|------|---------|--------|
| `variant` | string | `'primary'` | `primary`, `secondary`, `danger`, `success`, `ghost`, `warning` |
| `size` | string | `'md'` | `sm`, `md`, `lg` |
| `fullWidth` | boolean | `false` | — |
| `disabled` | boolean | `false` | — |
| `loading` | boolean | `false` | Shows spinner, disables button |
| `icon` | ReactNode | — | Icon element displayed before text |
| `type` | string | `'button'` | `button`, `submit` |
| `className` | string | `''` | Additional CSS classes |

**Rendering:** `<button>` with CSS classes `btn btn-{variant} btn-{size}`. When `loading`, shows `<span className="btn-spinner">` instead of icon.

---

### 6.2 Input (`src/components/Input.jsx`)

| Prop | Type | Default | Description |
|------|------|---------|-------------|
| `label` | string | — | Label text shown above input |
| `type` | string | `'text'` | Input type; `password` gets show/hide toggle |
| `value` | string | — | Controlled value |
| `onChange` | function | — | Change handler |
| `placeholder` | string | — | Placeholder text |
| `error` | string | — | Error message shown below input |
| `icon` | ReactNode | — | Leading icon inside input |
| `disabled` | boolean | `false` | — |
| `required` | boolean | `false` | Shows `*` after label |

**Password toggle:** When `type="password"`, a toggle button with `Eye`/`EyeOff` icon allows show/hide.

**Structure:**
```
[Label *]
┌─[Icon]─[Input Field]─[Eye Toggle]─┐
└────────────────────────────────────┘
[Error message in red]
```

---

### 6.3 Card (`src/components/Card.jsx`)

| Prop | Type | Default | Description |
|------|------|---------|-------------|
| `glass` | boolean | `true` | Glassmorphism styling |
| `hover` | boolean | `false` | Scale/shadow on hover |
| `onClick` | function | — | Makes card clickable |
| `className` | string | `''` | Additional CSS classes |

---

### 6.4 Badge (`src/components/Badge.jsx`)

| Prop | Type | Default | Values |
|------|------|---------|--------|
| `variant` | string | `'default'` | `default`, `primary`, `success`, `danger`, `warning`, `info`, `secondary` |
| `size` | string | `'md'` | `sm`, `md` |

---

### 6.5 Modal (`src/components/Modal.jsx`)

| Prop | Type | Default | Description |
|------|------|---------|-------------|
| `isOpen` | boolean | — | Controls visibility |
| `onClose` | function | — | Close handler |
| `title` | string | — | Modal header title |
| `children` | ReactNode | — | Modal body content |
| `footer` | ReactNode | — | Optional footer content |
| `size` | string | `'md'` | `sm`, `md`, `lg` |
| `closeOnBackdrop` | boolean | `true` | Click backdrop to close |

**Structure:** Backdrop overlay → centered modal with header (title + X close button) → body → optional footer. Uses `animate-scaleIn` animation.

---

### 6.6 LoadingSpinner (`src/components/LoadingSpinner.jsx`)

| Prop | Type | Default |
|------|------|---------|
| `size` | string | `'md'` |
| `text` | string | `''` |

Renders centered spinner animation + optional text below.

---

### 6.7 FileUpload (`src/components/FileUpload.jsx`)

**Features:**
- Drag-and-drop zone with visual feedback
- Click to browse file selector
- File validation: allowed types (PDF, JPEG, PNG, Word, Excel), max 10MB
- Visual states: drop zone → selected file info → upload progress bar → success/error
- Shows file name, size (formatted), and remove button

| Prop | Type | Description |
|------|------|-------------|
| `onFileUploaded` | `async (file, onProgress)` | Callback when file is uploaded. `onProgress(percent)` for progress bar. |
| `maxSize` | number | Default `10 * 1024 * 1024` (10MB) |
| `accept` | array | Allowed MIME types |

**Upload Flow:**
1. User selects/drops file → validation
2. File info displayed with `Upload File` button
3. Button triggers `onFileUploaded(file, progressCallback)`
4. Progress bar fills during upload
5. Success message with checkmark, then auto-reset after 2s

---

### 6.8 BlockchainAudit (`src/components/BlockchainAudit.jsx`)

**Displayed on:** `ViewRecord` page under "Blockchain Audit" tab.

**Sections:**
1. **Verification Status Badge:** Green "✅ Verified" or orange "⚠️ Integrity Check" depending on `verification.isValid`
2. **Audit Trail Timeline:** Timeline of blockchain entries with:
   - Action icon (CREATE=blue, UPDATE=orange, DELETE=red, ACCESS=green)
   - Action name, timestamp
   - Performed by (user + role)
   - Wallet address (truncated, monospace)
   - Data hash (truncated, clickable to copy)
3. **Blockchain info footer:** "All transactions are permanent and immutable"

**API calls on mount:**
- `api.getBlockchainAudit(recordId)` → returns `{ audits: [...] }`
- `api.verifyRecordIntegrity(recordId)` → returns `{ isValid, currentHash }`

---

## 7. Pages — Auth Screens

### 7.1 Login Page (`/login`)

**File:** `src/pages/Login.jsx`

**UI Layout:**
```
┌──────────────────────────────────┐
│     "Welcome Back"               │
│     "Sign in to your account"    │
│                                  │
│  [Toggle: Email / Phone]         │
│  [Email/Phone Input]             │
│  [Password Input]                │
│                                  │
│  [Forgot Password? link]        │
│                                  │
│  [Login Button - full width]     │
│                                  │
│  "Don't have an account?"        │
│  [Sign Up link → /signup]        │
│                                  │
│  [Server Error Alert]            │
└──────────────────────────────────┘
```

**State:**
| Variable | Type | Initial | Purpose |
|----------|------|---------|---------|
| `formData` | object | `{identifier:'', password:''}` | Form values |
| `errors` | object | `{}` | Validation errors per field |
| `serverError` | string | `''` | Backend error message |
| `loading` | boolean | `false` | Submit in progress |
| `loginMethod` | string | `'email'` | Toggle between `'email'` and `'phone'` |
| `showForgotPassword` | boolean | `false` | Forgot password modal toggle |
| `forgotEmail` | string | `''` | Forgot password email input |
| `forgotLoading` | boolean | `false` | Forgot password loading |
| `forgotSuccess` | string | `''` | Success message |
| `forgotError` | string | `''` | Error message |

**Login Flow:**
1. User enters email/phone + password
2. Client-side validation (non-empty fields)
3. `auth.login(identifier, password, isPhone)` → API call
4. On success → `navigate('/dashboard')`
5. On error → show `serverError`

**Forgot Password Modal:**
- Input for email
- Calls `api.forgotPassword(email)`
- Shows success or error message
- Close resets state

---

### 7.2 Signup Page (`/signup`)

**File:** `src/pages/Signup.jsx`

**Multi-step flow with 2 steps:**

**Step 1: Registration Form**
```
┌──────────────────────────────────┐
│     "Create Account"             │
│     "Join our healthcare..."     │
│                                  │
│  [First Name]  [Last Name]       │
│  [Email Address]                 │
│  [Phone Number]                  │
│  [Date of Birth]                 │
│  [Role Selector: dropdown]       │
│    • Patient                     │
│    • Doctor                      │
│    • Lab Assistant               │
│  [Password] + strength meter     │
│  [Confirm Password]              │
│                                  │
│  [Create Account Button]         │
│                                  │
│  "Already have an account?"      │
│  [Login link → /login]           │
└──────────────────────────────────┘
```

**Step 2: OTP Verification**
```
┌──────────────────────────────────┐
│     "Verify Email"               │
│     "Enter the 6-digit code..."  │
│                                  │
│  [_ _ _ _ _ _]  (6 OTP inputs)  │
│                                  │
│  [Verify Button]                 │
│  [Resend OTP link]               │
│  [Timer countdown: Resend in Xs] │
│  [Server Error Alert]            │
└──────────────────────────────────┘
```

**State:**
| Variable | Type | Initial | Purpose |
|----------|------|---------|---------|
| `step` | number | `1` | Current step (1 or 2) |
| `formData` | object | `{firstName, lastName, email, phoneNumber, dateOfBirth, role, password, confirmPassword}` | Registration form |
| `otp` | array | `['','','','','','']` | 6-digit OTP inputs |
| `errors` | object | `{}` | Validation errors |
| `serverError` | string | `''` | Backend error |
| `loading` | boolean | `false` | Submit loading |
| `resendCooldown` | number | `0` | Countdown seconds for resend |

**Validation Rules (Step 1):**
- All fields required
- Email format validation
- Phone number format validation
- Password: min 8 chars, 1 uppercase, 1 lowercase, 1 number, 1 special char
- Confirm password must match

**Password Strength Meter:**
- Visual bar that fills based on password complexity
- Color-coded (red → orange → green)
- Lists unmet requirements with ✗ icons
- Shows ✓ "All requirements met!" when valid

**OTP Input:**
- 6 individual single-character inputs
- Auto-focus next input on entry
- Auto-focus previous on backspace
- Paste support (splits pasted string across inputs)

**Registration Flow:**
1. Validate form → `api.register(formData)` → move to Step 2
2. User enters OTP → `auth.verifyOtp(email, otp)` → navigate to `/dashboard`
3. Resend OTP: `api.resendOtp(email)` with cooldown timer (30 seconds)

---

## 8. Pages — Dashboards

### 8.0 Dashboard Router (`/dashboard`)

**File:** `src/pages/Dashboard.jsx`

Reads `user.role` from `AuthContext` and renders:
| Role | Component |
|------|-----------|
| `patient` | `PatientDashboard` |
| `doctor` | `DoctorDashboard` |
| `labassistant` | `LabAssistantDashboard` |
| `admin` | `AdminDashboard` |

---

### 8.1 Patient Dashboard

**File:** `src/pages/PatientDashboard.jsx`

**Layout:**
```
┌──────────────────────────────────────────────────┐
│ Welcome, {firstName}!                            │
│ Manage your medical records                      │
│                                     [Share All]  │
├──────────────────────────────────────────────────┤
│ [Stat: Total Records] [Stat: Recent (30 days)]   │
├──────────────────────────────────────────────────┤
│ Recent Medical Records                           │
│ ┌─────────┐ ┌─────────┐ ┌─────────┐             │
│ │ Record  │ │ Record  │ │ Record  │             │
│ │ Card    │ │ Card    │ │ Card    │             │
│ └─────────┘ └─────────┘ └─────────┘             │
│                          [View All Records →]    │
├──────────────────────────────────────────────────┤
│ [Upload Prompt Modal - if eligible]              │
└──────────────────────────────────────────────────┘
```

**State:**
| Variable | Type | Initial | Purpose |
|----------|------|---------|---------|
| `records` | array | `[]` | Patient's medical records |
| `loading` | boolean | `true` | Data loading state |
| `error` | string | `''` | Error message |
| `shareModalOpen` | boolean | `false` | Share individual record modal |
| `selectedRecord` | object | `null` | Record to share |
| `showUploadPrompt` | boolean | `false` | Upload prompt modal |

**API calls on mount:**
- `api.getPatientRecords(user._id, { limit: 10 })` → gets up to 10 recent records
- `api.checkUploadEligibility()` → checks if patient can self-upload (10-day window)

**Stats Grid:**
- **Total Records:** `records.length` with `FileText` icon, primary gradient
- **Recent Records:** count of records from last 30 days with `Clock` icon, success gradient

**Record Cards:** Each card shows:
- Record type badge (e.g., "Lab Test", "Prescription")
- Title
- Description (truncated to ~100 chars)
- Date + creator name
- File attachment count
- Click → navigates to `/records/{id}`
- Share button → opens `ShareRecordModal`

**Upload Prompt:** `UploadPromptModal` appears if `canUpload === true`, telling patient about 10-day upload window, with button to navigate to `/upload-records`.

---

### 8.2 Doctor Dashboard

**File:** `src/pages/DoctorDashboard.jsx`

**Layout:**
```
┌──────────────────────────────────────────────────┐
│ Welcome, Dr. {firstName}!                        │
│ Manage patient records           [Scan QR]       │
│                                  [Create Record] │
├──────────────────────────────────────────────────┤
│ [Stat: Records Created] [Stat: Patients]         │
├──────────────────────────────────────────────────┤
│ Recent Records Created                           │
│ (grid of Record Cards up to 6)                   │
├──────────────────────────────────────────────────┤
│ Quick Actions                                    │
│ ┌──────────────┐ ┌──────────────┐ ┌────────────┐│
│ │ Scan Patient │ │ Request      │ │ Create New ││
│ │ QR Code      │ │ Access       │ │ Record     ││
│ └──────────────┘ └──────────────┘ └────────────┘│
└──────────────────────────────────────────────────┘
```

**State:**
| Variable | Type | Purpose |
|----------|------|---------|
| `recentRecords` | array | First 6 records created by doctor |
| `stats` | object | `{ recordsCreated: 0, patientsCount: 0 }` |
| `loading` | boolean | Data loading |
| `scanQRModalOpen` | boolean | ScanQR modal toggle |
| `requestAccessModalOpen` | boolean | Request access modal toggle |

**API calls on mount:**
- `api.getRecordsByCreator(user._id)` → records created by this doctor
- Computes `patientsCount` from unique patient IDs in records

**Quick Actions (clickable cards):**
1. **Scan Patient QR** → Opens `ScanQRModal` → on access, navigates to patient records
2. **Request Access** → Opens `RequestAccessModal` → sends access request by patient email
3. **Create New Record** → Navigates to `/records/create`

---

### 8.3 Lab Assistant Dashboard

**File:** `src/pages/LabAssistantDashboard.jsx`

**Layout:**
```
┌──────────────────────────────────────────────────┐
│ Welcome, {firstName}!                            │
│ Manage lab tests and upload results              │
│                          [Scan Patient QR]       │
│                          [Create Lab Record]     │
├──────────────────────────────────────────────────┤
│ [Stat: Lab Tests Created: -] [Stat: Total: -]    │
├──────────────────────────────────────────────────┤
│ Quick Actions                                    │
│ ┌──────────────────┐ ┌──────────────────┐        │
│ │ Create Lab Test  │ │ View Records     │        │
│ └──────────────────┘ └──────────────────┘        │
└──────────────────────────────────────────────────┘
```

**Notes:** Stats are placeholder (`-`). Uses `ScanQRModal` for QR scanning. Simpler than doctor dashboard.

---

### 8.4 Admin Dashboard

**File:** `src/pages/AdminDashboard.jsx`

**Layout:**
```
┌──────────────────────────────────────────────────┐
│ Admin Dashboard                                  │
│ System audit logs and error monitoring           │
├──────────────────────────────────────────────────┤
│ [Total Errors] [Today's Errors]                  │
│ [Total Activities] [Today's Activities]           │
├──────────────────────────────────────────────────┤
│ Audit Logs                                       │
│ [Filter: All / Errors & Warnings / Success/ Info]│
│                                                  │
│ ┌─[XCircle]─ Failed Login Attempt ──── [ERROR]──┐│
│ │ User: Unknown                                 ││
│ │ Time: Dec 15, 2024                            ││
│ │ Details: Invalid credentials for...           ││
│ └───────────────────────────────────────────────┘│
│ ┌─[CheckCircle]─ Record Created ──── [SUCCESS]──┐│
│ │ ...                                           ││
│ └───────────────────────────────────────────────┘│
└──────────────────────────────────────────────────┘
```

**Filter:** Dropdown with options: All Activities, Errors & Warnings, Success, Info.

**Audit Log Cards:** Each shows:
- Type icon: `XCircle` (error), `AlertCircle` (warning), `CheckCircle` (success), `Activity` (info)
- Action name + Badge with type
- User who performed action + timestamp
- Details description

**Note:** Currently uses mock data. In production, would fetch from `api.getAuditLogs()`.

---

## 9. Pages — Medical Records

### 9.1 Records List (`/records`)

**File:** `src/pages/RecordsList.jsx`

**Layout:**
```
┌──────────────────────────────────────────────────┐
│ [Back to Shared Records - if patientId filter]   │
│ Medical Records (or "{Name}'s Medical Records")  │
│ "View and manage all records"    [Create Button] │
├──────────────────────────────────────────────────┤
│ [🔍 Search records by title, description, type] │
├──────────────────────────────────────────────────┤
│ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ │
│ │ [FileText]  │ │ [FileText]  │ │ [FileText]  │ │
│ │ [Type Badge]│ │ [type Badge]│ │ [Type Badge]│ │
│ │ Title       │ │ Title       │ │ Title       │ │
│ │ Desc...     │ │ Desc...     │ │ Desc...     │ │
│ │ 📅 Date     │ │ 📅 Date     │ │ 📅 Date     │ │
│ │ 👤 Creator  │ │ 👤 Creator  │ │ 👤 Creator  │ │
│ │ 📎 2 files  │ │             │ │ 📎 1 file   │ │
│ └─────────────┘ └─────────────┘ └─────────────┘ │
├──────────────────────────────────────────────────┤
│ Showing X of Y records                           │
└──────────────────────────────────────────────────┘
```

**Features:**
- Search bar filters by title, description, or record type (client-side)
- URL query param `?patientId=...` allows viewing another patient's records (for doctors)
- Grid layout of record cards
- Click any card → navigate to `/records/{id}`
- Empty state with icon + "No Records Found" message
- Create button visible only for non-patients and when no patientId filter

**API call:** `api.getPatientRecords(patientId)` — patientId from URL query or current user

---

### 9.2 View Record (`/records/:id`)

**File:** `src/pages/ViewRecord.jsx`

**Tab-based layout with 2 tabs:**

**Tab 1: Details**
```
┌──────────────────────────────────────────────────┐
│ [← Back to Dashboard]                            │
├──────────────────────────────────────────────────┤
│ [Details Tab] [Blockchain Audit Tab]             │
├──────────────────────────────────────────────────┤
│ [FileText icon 32px]                             │
│ Record Title                                     │
│ [Type Badge]  📅 Created Date                    │
│                                                  │
│ --- Description ---                              │
│ Full description text                            │
│                                                  │
│ --- Patient Information ---                      │
│ Name: {firstName} {lastName}                     │
│ Email: {email}                                   │
│                                                  │
│ --- Created By ---                               │
│ Name: {firstName} {lastName}                     │
│ Role: {role}                                     │
│                                                  │
│ --- Attached Files (N) ---                       │
│ ┌────────────────────────────────────────┐       │
│ │ [FileText] filename.pdf    [Download] │       │
│ │            1.25 KB                     │       │
│ │            ⚠️ Not Available (if missing)│      │
│ └────────────────────────────────────────┘       │
└──────────────────────────────────────────────────┘
```

**Tab 2: Blockchain Audit**
- Renders `BlockchainAudit` component (see section 6.8)

**File handling:**
- On mount, checks file existence for each file: `api.checkFileExists(file.key)`
- Shows warning badge if file was deleted from storage
- Download button: `api.getPresignedDownloadUrl(file.key, recordId)` → opens URL in new tab

---

### 9.3 Create Record (`/records/create`)

**File:** `src/pages/CreateRecord.jsx`

**Multi-step form:**

**Step 1: Find Patient**
```
┌──────────────────────────────────────────────────┐
│ [← Back to Dashboard]                            │
│ Create Medical Record                            │
│ Add a new medical record for a patient           │
├──────────────────────────────────────────────────┤
│ [Error Alert]                                    │
│                                                  │
│ Step 1: Find Patient                             │
│ [Toggle: Search by Email / Search by Phone]      │
│ [Email/Phone Input]          [Verify Patient ✓]  │
│                                                  │
│ ✅ Patient Found:                                │
│    {firstName} {lastName}                        │
│    {email} • {phoneNumber}                       │
└──────────────────────────────────────────────────┘
```

**Step 2: Record Information (shown after patient verified)**
```
┌──────────────────────────────────────────────────┐
│ Step 2: Record Information                       │
│ [Record Title input]                             │
│ [Record Type dropdown]                           │
│   • Prescription                                 │
│   • Lab Test                                     │
│   • Scan                                         │
│   • Report                                       │
│   • Other                                        │
│ [Description textarea]                           │
│                                                  │
│ Step 3: Attach Files (Optional)                  │
│ [FileUpload component]                           │
│ N file(s) ready to attach:                       │
│  • file1.pdf                                     │
│  • file2.jpg                                     │
│                                                  │
│ [Cancel]  [Create Medical Record]                │
└──────────────────────────────────────────────────┘
```

**Patient search toggle:** Email / Phone with radio-style buttons. Once verified, inputs become disabled.

**File upload flow:**
1. `FileUpload` component handles selection and upload to R2
2. Gets presigned URL: `api.getPresignedUploadUrl({filename, contentType, patientId})`
3. Uploads to R2: `api.uploadFileToR2(uploadUrl, file)`
4. Stores file info in state: `{fileKey, filename, contentType, size}`
5. On form submit: creates record → links each file via `api.addFileToRecord(recordId, fileInfo)`

**Duplicate detection:** Checks if filename already exists in `uploadedFiles` before uploading.

---

### 9.4 Upload Records (`/upload-records`)

**File:** `src/pages/UploadRecords.jsx`

**Patient-only page for self-uploading historical records during a 10-day window after registration.**

**Layout:**
```
┌──────────────────────────────────────────────────┐
│ [Upload icon] Upload Your Medical Records        │
│ Digitize your historical records     [X days ⏱] │
├──────────────────────────────────────────────────┤
│ [AI Verification] [Supported: PDF/Images] [One-Time]│
├──────────────────────────────────────────────────┤
│ [Error Alert]                                    │
│                                                  │
│ ┌────── Upload Zone ──────┐                      │
│ │ [Upload icon 48px]      │                      │
│ │ Click to select files   │                      │
│ │ or drag and drop        │                      │
│ │ PDF/images up to 50MB   │                      │
│ └─────────────────────────┘                      │
│                                                  │
│ Selected Files (N)                               │
│ ┌─[FileText] filename.pdf ─── 1.2MB ── [✓/✗]──┐│
│ └──────────────────────────────────────────────┘│
│                                                  │
│ [Cancel]  [Upload N Files]                       │
└──────────────────────────────────────────────────┘
```

**Eligibility check:** On mount calls `api.checkUploadEligibility()`. If `canUpload === false`, redirects to dashboard.

**Upload flow per file:**
1. Get presigned URL
2. Upload to R2
3. Create record with title = filename (without extension), description = "Self-uploaded medical record", type = "other"
4. Add file to record

**File status icons:** `Clock` (uploading), `CheckCircle` (success), `XCircle` (error)

---

## 10. Pages — Sharing & Access

### 10.1 Access Requests Page (`/shared-records`)

**File:** `src/pages/AccessRequests.jsx` (565 lines — largest page)

**This page behaves differently based on user role:**

**Patient View:**
```
┌──────────────────────────────────────────────────┐
│ Access Requests & Shared Records                 │
│ Manage who can access your medical records       │
├──────────────────────────────────────────────────┤
│ Pending Requests (N)                             │
│ ┌───────────────────────────────────────────────┐│
│ │ [User icon] Dr. John Smith                    ││
│ │ Doctor                         ⏱ Pending     ││
│ │ Message: "I need access to..."                ││
│ │ 📅 Requested Dec 15, 2024                     ││
│ │ [Approve ✓]  [Deny ✗]                        ││
│ └───────────────────────────────────────────────┘│
│                                                  │
│ Shared With (N)  — who patient gave access to    │
│ ┌───────────────────────────────────────────────┐│
│ │ [User icon] Dr. Sarah Smith                   ││
│ │ Doctor                         ✓ Approved     ││
│ │ All medical records                           ││
│ │ 📅 Granted Dec 10, 2024                       ││
│ │ ⏱ Shared 5 days ago                          ││
│ │ ∞ Permanent access                            ││
│ │ [Revoke Access - danger]                      ││
│ └───────────────────────────────────────────────┘│
│                                                  │
│ Shared Records (N) — individual shared records   │
│ (Grid of record cards with View Details button)  │
└──────────────────────────────────────────────────┘
```

**Doctor/Lab Assistant View:**
```
┌──────────────────────────────────────────────────┐
│ My Requests & Shared Records                     │
│ View your access requests and shared records     │
├──────────────────────────────────────────────────┤
│ Pending Requests (N) — sent requests             │
│ ┌───────────────────────────────────────────────┐│
│ │ Request to: Jane Wilson                       ││
│ │ patient@email.com              ⏱ Pending     ││
│ │ Your message: "..."                           ││
│ │ 📅 Sent Dec 15, 2024                          ││
│ └───────────────────────────────────────────────┘│
│                                                  │
│ Request History (N) — past requests              │
│ ┌───────────────────────────────────────────────┐│
│ │ Request to: John Doe                          ││
│ │ john@email.com                 ✓ Approved     ││
│ │ ⏱ Access granted 3 days ago                  ││
│ │ ∞ Permanent access                            ││
│ │ [View Patient Records]                        ││
│ └───────────────────────────────────────────────┘│
│                                                  │
│ Shared via QR Code (N)                           │
│ ┌───────────────────────────────────────────────┐│
│ │ John Doe — john@email.com                     ││
│ │ QR Access                                     ││
│ │ All records (Temporary)                       ││
│ │ 📅 Accessed Dec 14 — Expires Dec 15           ││
│ │ 👁 3 total views                              ││
│ │ [View Patient Records]                        ││
│ └───────────────────────────────────────────────┘│
│                                                  │
│ Shared Records (N) — records shared with doctor  │
│ (same grid as patient view)                      │
└──────────────────────────────────────────────────┘
```

**Revoke Access Modal (Patient only):**
```
┌──────────────────────────────────────────────────┐
│ Revoke Access                                    │
│                                                  │
│ You are about to revoke {doctorName}'s access    │
│                                                  │
│ ⊙ Immediately                                   │
│   Access will be revoked right now               │
│ ○ After 4 hours                                  │
│ ○ After 8 hours                                  │
│                                                  │
│ [Cancel]  [Revoke Access]                        │
└──────────────────────────────────────────────────┘
```

**API calls:**

For **Patient:**
- `api.getPendingRequests()` → incoming access requests
- `api.getSharedRecords()` → individually shared records
- `api.getGrantedAccess({ status: 'approved' })` → who patient granted access to
- `api.respondToRequest(requestId, 'approve' | 'deny')` → respond to request
- `api.revokeAccess(requestId, 'immediate' | '4h' | '8h')` → revoke

For **Doctor/Lab:**
- `api.getMyRequests()` → sent access requests (splits pending vs history)
- `api.getSharedRecords()` → records shared with them
- `api.getSharedViaLinks()` → patients accessed via QR share links

---

## 11. Pages — Admin

### 11.1 User Management (`/users`)

**File:** `src/pages/UserManagement.jsx`

**Layout:**
```
┌──────────────────────────────────────────────────┐
│ User Management                                  │
│ Manage all system users                          │
├──────────────────────────────────────────────────┤
│ [🔍 Search by name, email, or role]              │
├──────────────────────────────────────────────────┤
│ Filter by Role: [All ▼]  Filter by Status: [All ▼]│
├──────────────────────────────────────────────────┤
│ [Total Users: N] [Patients: N] [Doctors: N] [Lab: N]│
├──────────────────────────────────────────────────┤
│ | Name    | Email    | Role   | Status | Joined | Actions |
│ |---------|----------|--------|--------|--------|---------|
│ | [AV] John | john@..| Patient| Active | Dec 1  | [Edit][Deactivate]|
│ | [AV] Dr.S | dr@..  | Doctor | Active | Dec 1  | [Edit][Deactivate]|
├──────────────────────────────────────────────────┤
│ Showing X of Y users                             │
└──────────────────────────────────────────────────┘
```

**Features:**
- Search bar (client-side filtering)
- Role filter dropdown: All, Patient, Doctor, Lab Assistant, Admin
- Status filter dropdown: All, Active, Inactive
- Stats cards: Total Users, Patients, Doctors, Lab Assistants
- Table with columns: Name (with avatar), Email, Role (badge), Status (badge), Joined date, Actions
- Actions: Edit (opens `EditUserModal`) + Activate/Deactivate toggle
- Cannot edit own account

**API calls:**
- `api.getAllUsers(params)` → with optional role/isActive filters
- `api.updateUserStatus(userId, isActive)` → toggle user active status
- `api.updateUser(userId, userData)` → edit user details

---

## 12. Pages — User Profile

### Profile (`/profile`)

**File:** `src/pages/Profile.jsx`

**Layout:**
```
┌──────────────────────────────────────────────────┐
│ My Profile                                       │
│ View and manage your account information         │
├──────────────────────────────────────────────────┤
│ ┌─── Profile Card ──────────────────────────────┐│
│ │ [Large Avatar: JD]                            ││
│ │ John Doe                                      ││
│ │ Patient                                       ││
│ │                                               ││
│ │ Email: john@example.com                       ││
│ │ Phone: +1234567890                            ││
│ │ DOB: Jan 15, 1990                             ││
│ │ Account Created: Dec 1, 2024                  ││
│ │                                               ││
│ │ [Edit Profile button]                         ││
│ └───────────────────────────────────────────────┘│
│                                                  │
│ ┌─── Share Card (Patient only) ─────────────────┐│
│ │ Share Medical Records                         ││
│ │ Share all records with QR code                ││
│ │ [Share All Records button]                    ││
│ └───────────────────────────────────────────────┘│
│                                                  │
│ ┌─── Security Card ────────────────────────────┐│
│ │ Keep your account secure                      ││
│ │ [Change Password button]                      ││
│ │                                               ││
│ │ (Expanded: change password form)              ││
│ │ [Current Password]                            ││
│ │ [New Password + strength meter]               ││
│ │ [Confirm Password]                            ││
│ │ [Change Password] [Cancel]                    ││
│ └───────────────────────────────────────────────┘│
└──────────────────────────────────────────────────┘
```

**Edit Profile (inline toggle):**
- Replaces info display with form
- Editable fields: Phone Number, Date of Birth
- Submit calls `api.updateProfile(profileData)` → updates context via `updateUser`

**Change Password:**
- Current, New, Confirm password inputs
- Password strength meter and requirement checklist
- Submit calls `api.changePassword(currentPassword, newPassword)`
- Success: auto-hides form after 2 seconds

**Share All Records (Patient only):**
- Opens `ShareAllModal` with the patient's ID

---

## 13. API Service — Full Endpoint Map

**File:** `src/services/api.js`

**Base URL:** `VITE_API_URL` env variable or `http://localhost:4000`

### Authentication

| Method | Endpoint | Function | Description |
|--------|----------|----------|-------------|
| POST | `/api/auth/register` | `api.register(userData)` | Register new user |
| POST | `/api/auth/verify-otp` | `api.verifyOtp(email, otp)` | Verify email OTP, returns tokens |
| POST | `/api/auth/resend-otp` | `api.resendOtp(email)` | Resend OTP email |
| POST | `/api/auth/login` | `api.login(identifier, password, isPhone)` | Login, returns tokens |
| POST | `/api/auth/forgot-password` | `api.forgotPassword(email)` | Send password reset email |
| PUT | `/api/auth/profile` | `api.updateProfile(data)` | Update user profile |
| PUT | `/api/auth/change-password` | `api.changePassword(current, new)` | Change password |
| GET | `/api/auth/verify-patient?email=` | (used internally) | Find patient by email |

### User Management (Admin)

| Method | Endpoint | Function |
|--------|----------|----------|
| GET | `/api/auth/users` | `api.getAllUsers()` |
| PUT | `/api/auth/users/:id/status` | `api.updateUserStatus(userId, isActive)` |

### Medical Records

| Method | Endpoint | Function | Description |
|--------|----------|----------|-------------|
| POST | `/api/records/` | `api.createRecord(data)` | Create new record |
| GET | `/api/records/:patientId` | `api.getPatientRecords(patientId, params)` | Get patient's records |
| GET | `/api/records/view/:recordId` | `api.getRecord(recordId)` | Get single record |
| GET | `/api/records/my-records` | `api.getRecordsByCreator(creatorId)` | Records created by current user |
| POST | `/api/records/:recordId/files` | `api.addFileToRecord(recordId, fileData)` | Attach file to record |

### Sharing & Access

| Method | Endpoint | Function | Description |
|--------|----------|----------|-------------|
| POST | `/api/records/share-all` | `api.generateShareAllToken(duration)` | Generate QR share link |
| GET | `/api/records/shared/all/:token` | (direct fetch) | Access shared records via token |
| GET | `/api/records/shared-via-links` | `api.getSharedViaLinks()` | QR links accessed by doctor |

### Access Requests

| Method | Endpoint | Function | Description |
|--------|----------|----------|-------------|
| POST | `/api/access-requests/` | `api.requestAccess(email, message)` | Doctor requests access |
| GET | `/api/access-requests/pending` | `api.getPendingRequests()` | Patient's pending requests |
| GET | `/api/access-requests/granted-access` | `api.getGrantedAccess(params)` | Who patient granted access to |
| GET | `/api/access-requests/my-requests` | `api.getMyRequests()` | Doctor's sent requests |
| PUT | `/api/access-requests/:id/respond` | `api.respondToRequest(id, action)` | Approve/deny |
| PUT | `/api/access-requests/:id/revoke` | `api.revokeAccess(id, timing)` | Revoke with timing options |
| DELETE | `/api/access-requests/:id` | `api.cancelAccessRequest(id)` | Cancel pending request |

### File Upload/Download

| Method | Endpoint | Function | Description |
|--------|----------|----------|-------------|
| POST | `/api/upload/presigned-upload` | `api.getPresignedUploadUrl(data)` | Get R2 upload URL |
| PUT | `{presignedUrl}` | `api.uploadFileToR2(url, file)` | Upload file to R2 storage |
| POST | `/api/upload/presigned-download` | `api.getPresignedDownloadUrl(key, recordId)` | Get R2 download URL |
| GET | `/api/upload/check-file/:key` | `api.checkFileExists(key)` | Check if file exists |

### Blockchain

| Method | Endpoint | Function |
|--------|----------|----------|
| GET | `/api/blockchain/audit/:recordId` | `api.getBlockchainAudit(recordId)` |
| GET | `/api/blockchain/verify/:recordId` | `api.verifyRecordIntegrity(recordId)` |

---

## 14. Utilities & Constants

### Constants (`src/utils/constants.js`)

```javascript
USER_ROLES = { PATIENT: 'patient', DOCTOR: 'doctor', LAB_ASSISTANT: 'labassistant', ADMIN: 'admin' }
RECORD_TYPES = { PRESCRIPTION: 'prescription', LAB_TEST: 'lab_test', SCAN: 'scan', REPORT: 'report' }
PASSWORD_REQUIREMENTS = { minLength: 8, requireUppercase: true, requireLowercase: true, requireNumber: true, requireSpecial: true }
PAGINATION = { defaultLimit: 10, maxLimit: 50 }
OTP_SETTINGS = { length: 6, resendCooldown: 30 (seconds), expiryMinutes: 10 }
```

### Utility Functions (`src/utils/utils.js`)

| Function | Description |
|----------|-------------|
| `formatDate(date)` | Formats to locale date string |
| `formatRole(role)` | Capitalizes role name (e.g., `labassistant` → `Lab Assistant`) |
| `validatePassword(pwd)` | Returns `{ isValid, errors[] }` checking all requirements |
| `getPasswordStrength(pwd)` | Returns `{ level, color, text }` for strength meter |
| `validateEmail(email)` | Regex email validation |
| `validatePhone(phone)` | Regex phone validation |
| `storage.get/set/remove(key)` | Safe `localStorage` wrapper with JSON parse/stringify |
| `tokenManager.getAccessToken/setTokens/clearTokens()` | JWT token management |
| `generateId()` | Random ID generator |
| `truncateText(text, maxLen)` | Truncate with ellipsis |

---

## 15. Modals — Complete Reference

### 15.1 ShareRecordModal
- **Trigger:** Share button on individual record card (Patient Dashboard)
- **Props:** `isOpen`, `onClose`, `record`
- **Features:** Duration selector (4h / 24h / 7d) → Generate QR Code → QR + copyable link
- **QR:** Uses `QRCodeSVG` with dark background (#111827) and white foreground

### 15.2 ShareAllModal
- **Trigger:** "Share All Records" button on Profile or Patient Dashboard
- **Props:** `isOpen`, `onClose`, `patientId`
- **API call:** `api.generateShareAllToken(duration)` → returns `shareLink`
- **Similar to ShareRecordModal** but for all records

### 15.3 ScanQRModal
- **Trigger:** "Scan QR" button on Doctor/Lab Dashboard
- **Props:** `isOpen`, `onClose`, `onAccessRecords`
- **Input:** Text field for pasting share link
- **Validates:** Regex pattern `/\/shared\/all\/([A-Za-z0-9_-]+)$/`
- **API call:** Direct `fetch` to `/api/records/shared/all/{token}`
- **onAccessRecords callback:** `{ token, isAllRecords, patient, records, expiresAt, accessCount }`
- **Navigation:** On success, navigates to patient's records page

### 15.4 RequestAccessModal
- **Trigger:** "Request Access" button on Doctor Dashboard
- **Props:** `isOpen`, `onClose`, `onSuccess`
- **Fields:** Patient email (required) + message textarea (optional, max 500 chars)
- **API call:** `api.requestAccess(patientEmail, message)`
- **Error handling:** 409 = duplicate request, 404 = patient not found
- **Info box:** Explains what happens next (patient notified, can approve/deny, 7-day expiry)

### 15.5 EditUserModal
- **Trigger:** Edit button in User Management table
- **Props:** `isOpen`, `onClose`, `user`, `onSave`
- **Editable fields:** firstName, lastName, role, isActive status

### 15.6 UploadPromptModal
- **Trigger:** Auto-shown on Patient Dashboard if upload eligible
- **Tells patient about 10-day upload window
- **Button navigates to `/upload-records`

### 15.7 ConfirmModal
- **Generic confirmation dialog** with customizable message and actions

---

## 16. Data Models

### User Object
```json
{
  "_id": "string",
  "firstName": "string",
  "lastName": "string",
  "email": "string",
  "phoneNumber": "string",
  "dateOfBirth": "ISO date string",
  "role": "patient | doctor | labassistant | admin",
  "isActive": true,
  "isVerified": true,
  "createdAt": "ISO date string"
}
```

### Medical Record Object
```json
{
  "_id": "string",
  "patientId": { "_id", "firstName", "lastName", "email" },
  "createdBy": { "_id", "firstName", "lastName", "role" },
  "title": "string",
  "description": "string",
  "recordType": "prescription | lab_test | scan | report | other",
  "files": [
    { "key": "string", "filename": "string", "contentType": "string", "size": 1234 }
  ],
  "createdAt": "ISO date string",
  "updatedAt": "ISO date string"
}
```

### Access Request Object
```json
{
  "_id": "string",
  "requesterId": { "_id", "firstName", "lastName", "role" },
  "patientId": { "_id", "firstName", "lastName", "email" },
  "message": "string",
  "status": "pending | approved | denied | revoked",
  "createdAt": "ISO date string",
  "respondedAt": "ISO date string"
}
```

### Blockchain Audit Entry
```json
{
  "action": "CREATE | UPDATE | DELETE | ACCESS_GRANTED | ACCESS_REVOKED",
  "timestamp": "ISO date string",
  "userAddress": "wallet address string",
  "dataHash": "SHA-256 hash string",
  "metadata": { "createdBy": "name", "role": "role" }
}
```

---

## 17. Security & Token Management

- **JWT Authentication:** Access token + refresh token stored in `localStorage`
- **Token flow:**
  - Login/OTP verification → receives `accessToken` + `refreshToken`
  - All authenticated API calls include `Authorization: Bearer {accessToken}` header
  - Logout clears both tokens and user data from localStorage
- **Protected Routes:** `ProtectedRoute` component redirects unauthenticated users to `/login`
- **Password Requirements:** 8+ chars, uppercase, lowercase, number, special character
- **OTP:** 6-digit, 10-minute expiry, 30-second resend cooldown

---

## 18. Web UI Upgrade Guidelines

When upgrading the web frontend UI, preserve all existing functionality, API calls, and state management while improving the visual design:

1. **Modern Design System:**
   - Upgrade to a polished dark theme with refined gradients, subtle shadows, and layered depth
   - Use a consistent spacing/typography scale (e.g., 4px grid, Inter/Outfit font)
   - Improve color palette — move from basic CSS variable colors to a curated, harmonious palette
   - Add micro-animations (button hover, card transitions, page enter/exit, skeleton loaders)

2. **Component Upgrades:**
   - Enhance `Card` with better glassmorphism (more refined blur, subtle borders, depth layers)
   - Improve `Button` with smooth press feedback, gradient variants, and icon alignment
   - Upgrade `Input` with floating labels, focus animations, and better error styling
   - Add toast notifications instead of inline error/success messages
   - Upgrade `Modal` with smoother enter/exit animations and better backdrop

3. **Layout Improvements:**
   - Redesign sidebar with collapsible animation, active indicator line, and grouped sections
   - Add breadcrumb navigation for nested pages (e.g., Records → View Record)
   - Improve mobile responsiveness with bottom navigation bar instead of hamburger sidebar
   - Add a proper dashboard grid system with drag-and-drop widget positioning

4. **Data Visualization:**
   - Add charts/graphs to dashboards (record counts over time, record types distribution)
   - Improve the blockchain audit timeline with a more polished vertical timeline design
   - Add visual status indicators for file uploads (animated progress rings)

5. **UX Enhancements:**
   - Add skeleton loading states instead of spinner-only loading
   - Implement infinite scroll or "Load More" for records lists
   - Add keyboard shortcuts for common actions
   - Improve empty states with illustrations and helpful CTAs
   - Add search with debounce and highlighted results

6. **Performance & Polish:**
   - Lazy load pages with `React.lazy()` and `Suspense`
   - Add page transition animations (fade/slide between routes)
   - Compress and optimize images before upload (client-side)
   - Add a global command palette (Ctrl+K) for quick navigation
