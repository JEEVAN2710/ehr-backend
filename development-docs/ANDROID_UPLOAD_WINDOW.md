# EHR Backend Integration Specifications for Android App

## 📋 Overview

This document provides **exact backend specifications** for connecting the Android EHR app to the backend API. All information is accurate and based on the current production backend implementation.

---

## 🔗 1. API Endpoint Confirmation

### Base URLs

**Local Development:**
```
http://10.0.2.2:5000/api
```
*Note: `10.0.2.2` is the Android emulator's alias for localhost*

**Production:**
```
https://ehr-backend-production.onrender.com/api
```

### Patient Records Endpoints

#### ✅ **Get Patient's Own Records** (Authenticated Patient)
```
GET /api/records/{patientId}
Authorization: Bearer {token}
```

**Important Note for Patients:**
- If the patient is fetching **their own records**, use their actual patient ID from the token
- The backend validates that `req.user._id === patientId` for patients
- This is the correct endpoint - **NO** `/records/me` endpoint exists

**Example for Patient:**
```
GET /api/records/507f1f77bcf86cd799439011
Authorization: Bearer eyJhbGc...
```

#### ✅ **Get Records Shared With Me**
```
GET /api/records/shared-with-me
Authorization: Bearer {token}
```

Returns all records that have been explicitly shared with the authenticated user.

#### ✅ **Get Records Created By Me** (Doctor/Lab Assistant Only)
```
GET /api/records/my-records
Authorization: Bearer {token}
```

This is a special endpoint for doctors and lab assistants to see records they created.

---

## 📦 2. File URL Format

### File Structure in JSON Response

Files are stored as an **array of file objects** within each medical record. Here's the exact structure:

```json
{
  "success": true,
  "message": "Records retrieved successfully",
  "data": {
    "records": [
      {
        "_id": "507f1f77bcf86cd799439011",
        "patientId": {
          "_id": "507f1f77bcf86cd799439010",
          "firstName": "John",
          "lastName": "Doe",
          "email": "john@example.com"
        },
        "createdBy": {
          "_id": "507f1f77bcf86cd799439012",
          "firstName": "Dr. Sarah",
          "lastName": "Lee",
          "email": "sarah@example.com",
          "role": "doctor"
        },
        "role": "doctor",
        "title": "Blood Test Results",
        "description": "Complete Blood Count",
        "recordType": "labtest",
        "files": [
          {
            "key": "medical-records/507f1f77bcf86cd799439011/blood-test.pdf",
            "filename": "blood-test.pdf",
            "contentType": "application/pdf",
            "size": 245678,
            "uploadedAt": "2024-01-20T10:30:00.000Z",
            "_id": "507f1f77bcf86cd799439015"
          }
        ],
        "isShared": true,
        "sharedWith": ["507f1f77bcf86cd799439013"],
        "createdAt": "2024-01-20T10:30:00.000Z",
        "updatedAt": "2024-01-20T10:30:00.000Z"
      }
    ],
    "pagination": {
      "total": 25,
      "skip": 0,
      "limit": 10,
      "hasMore": true
    }
  }
}
```

### Important File URL Information

⚠️ **CRITICAL:** 
- Records **DO NOT** contain direct URLs (like `fileUrl: "https://..."`)
- Files are stored as an array with a **`key`** property
- The `key` is a **Cloudflare R2 object key**, NOT a full URL
- You MUST use a backend proxy endpoint to access files (see Section 3)

---

## 🔐 3. File Authentication & Access

### File Access Method: **Backend Proxy**

Files are stored in Cloudflare R2 (private bucket). They are **NOT publicly accessible**. You must use the backend proxy to access files.

### ✅ **Download/View File Endpoint**

```
GET /api/upload/download/{fileKey}
Authorization: Bearer {token}
```

**Example:**
```
GET /api/upload/download/medical-records/507f1f77bcf86cd799439011/blood-test.pdf
Authorization: Bearer eyJhbGc...
```

**Important:**
- Replace forward slashes (`/`) in the file key with URL encoding (`%2F`) if needed
- Or pass the entire key as a path parameter (most HTTP clients handle this automatically)

### File Download Implementation in Android

#### Option 1: Using Glide for Images
```java
RequestOptions options = new RequestOptions()
    .placeholder(R.drawable.placeholder)
    .error(R.drawable.error_image);

// Add auth header
LazyHeaders authHeaders = new LazyHeaders.Builder()
    .addHeader("Authorization", "Bearer " + token)
    .build();

GlideUrl glideUrl = new GlideUrl(
    baseUrl + "/upload/download/" + fileKey,
    authHeaders
);

Glide.with(context)
    .load(glideUrl)
    .apply(options)
    .into(imageView);
```

#### Option 2: Using OkHttp for PDF/Other Files
```java
public void downloadFile(String fileKey, String token) {
    String url = baseUrl + "/upload/download/" + URLEncoder.encode(fileKey, "UTF-8");
    
    Request request = new Request.Builder()
        .url(url)
        .header("Authorization", "Bearer " + token)
        .build();
        
    okHttpClient.newCall(request).enqueue(new Callback() {
        @Override
        public void onResponse(Call call, Response response) {
            if (response.isSuccessful()) {
                // Save file or display it
                InputStream inputStream = response.body().byteStream();
                // Handle file...
            }
        }
    });
}
```

#### Option 3: Using Retrofit
```java
// ApiService.java
@GET("upload/download/{fileKey}")
@Streaming
Call<ResponseBody> downloadFile(
    @Path(value = "fileKey", encoded = true) String fileKey,
    @Header("Authorization") String token
);

// Usage
Call<ResponseBody> call = apiService.downloadFile(
    fileKey, 
    "Bearer " + token
);

call.enqueue(new Callback<ResponseBody>() {
    @Override
    public void onResponse(Call<ResponseBody> call, Response<ResponseBody> response) {
        if (response.isSuccessful()) {
            // Save to file or display
            saveFile(response.body());
        }
    }
});
```

---

## 🔑 4. Authentication Requirements

### All API Calls Require Authentication

**Header Format:**
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Token Information
- **Access Token Validity:** 24 hours
- **Refresh Token Validity:** 7 days
- Tokens are JWT format
- Store securely in EncryptedSharedPreferences

### Automatic Token Refresh (Recommended)

Implement an OkHttp interceptor to automatically refresh tokens on 401 errors:

```java
public class AuthInterceptor implements Interceptor {
    @Override
    public Response intercept(Chain chain) throws IOException {
        Request request = chain.request();
        
        // Add auth header
        String token = TokenManager.getAccessToken(context);
        Request authenticatedRequest = request.newBuilder()
            .header("Authorization", "Bearer " + token)
            .build();
        
        Response response = chain.proceed(authenticatedRequest);
        
        // If 401, refresh token
        if (response.code() == 401) {
            synchronized (this) {
                String refreshToken = TokenManager.getRefreshToken(context);
                String newToken = refreshAccessToken(refreshToken);
                
                if (newToken != null) {
                    // Retry with new token
                    Request retryRequest = request.newBuilder()
                        .header("Authorization", "Bearer " + newToken)
                        .build();
                    return chain.proceed(retryRequest);
                } else {
                    // Refresh failed, redirect to login
                    redirectToLogin();
                }
            }
        }
        
        return response;
    }
}
```

---

## 📄 5. Complete Endpoint Reference

### Authentication Endpoints

```
POST /api/auth/register         - Register new user
POST /api/auth/verify-otp       - Verify OTP after registration
POST /api/auth/login            - Login user
POST /api/auth/refresh-token    - Refresh access token
```

### Medical Records Endpoints

```
GET  /api/records/{patientId}           - Get patient records (auth required)
GET  /api/records/my-records            - Get records created by me (doctor/lab)
GET  /api/records/shared-with-me        - Get records shared with me
GET  /api/records/view/{recordId}       - Get single record by ID
POST /api/records                       - Create new record
PUT  /api/records/{recordId}            - Update record
DELETE /api/records/{recordId}          - Delete record
POST /api/records/{recordId}/share      - Share record with users
DELETE /api/records/{recordId}/share/{userId} - Revoke sharing
POST /api/records/share-all             - Generate share-all QR token
GET  /api/records/shared/all/{token}    - Get records by share token (public)
GET  /api/records/shared-via-links      - Get QR-shared records (doctor)
GET  /api/records/upload-eligibility    - Check 10-day upload window (patient)
```

### File Upload/Download Endpoints

```
POST /api/upload/upload                 - Upload file (multipart)
GET  /api/upload/download/{fileKey}     - Download/view file (auth required)
POST /api/records/{recordId}/files      - Add file to existing record
```

### User Management Endpoints

```
GET  /api/users/profile                 - Get user profile
PUT  /api/users/profile                 - Update profile
PUT  /api/users/change-password         - Change password
```

---

## 📊 6. Sample JSON Responses

### Get Patient Records Response
```json
{
  "success": true,
  "message": "Records retrieved successfully",
  "data": {
    "records": [
      {
        "_id": "507f1f77bcf86cd799439011",
        "patientId": {
          "_id": "507f...",
          "firstName": "John",
          "lastName": "Doe",
          "email": "john@example.com"
        },
        "createdBy": {
          "_id": "507f...",
          "firstName": "Dr. Sarah",
          "lastName": "Lee",
          "email": "sarah@example.com",
          "role": "doctor"
        },
        "role": "doctor",
        "title": "Blood Test Results",
        "description": "Complete Blood Count",
        "recordType": "labtest",
        "files": [
          {
            "key": "medical-records/507f.../blood-test.pdf",
            "filename": "blood-test.pdf",
            "contentType": "application/pdf",
            "size": 245678,
            "uploadedAt": "2024-01-20T10:30:00.000Z"
          }
        ],
        "isShared": true,
        "sharedWith": ["507f..."],
        "createdAt": "2024-01-20T10:30:00.000Z",
        "updatedAt": "2024-01-20T10:30:00.000Z"
      }
    ],
    "pagination": {
      "total": 25,
      "skip": 0,
      "limit": 10,
      "hasMore": true
    }
  }
}
```

### Upload Eligibility Response
```json
{
  "success": true,
  "canUpload": true,
  "expiresAt": "2024-01-30T10:00:00.000Z",
  "daysRemaining": 7,
  "registrationDate": "2024-01-20T10:00:00.000Z",
  "message": "You can upload your old medical records! 7 day(s) remaining."
}
```

### Error Response Format
```json
{
  "success": false,
  "message": "Error description",
  "error": "Detailed error message"
}
```

---

## ⚙️ 7. Implementation Checklist for Zencoder

### Step 1: API Client Setup
- [ ] Configure Retrofit with base URL switching (dev/prod)
- [ ] Add authentication interceptor for Bearer tokens
- [ ] Implement automatic token refresh on 401
- [ ] Add logging interceptor for debugging

### Step 2: Patient Records
- [ ] Create RecordModel with nested File array
- [ ] Implement `GET /records/{patientId}` using user's own ID
- [ ] Parse `files` array from response
- [ ] Display file list in RecyclerView

### Step 3: File Download/Preview
- [ ] Implement file download using `GET /upload/download/{fileKey}`
- [ ] Add Authorization header to all file requests
- [ ] Use Glide with LazyHeaders for images
- [ ] Use OkHttp/Retrofit for PDF downloads
- [ ] Implement PDF viewer (AndroidPdfViewer or WebView)

### Step 4: File Upload
- [ ] Use Multipart for file upload to `/upload/upload`
- [ ] Get file key from upload response
- [ ] Add file to record using `/records/{recordId}/files`
- [ ] Show upload progress

### Step 5: Shared Records
- [ ] Implement `GET /records/shared-with-me`
- [ ] Show shared records in separate tab/section
- [ ] Display who shared the record (createdBy field)

### Step 6: Error Handling
- [ ] Handle 401 (unauthorized) → refresh token or login
- [ ] Handle 403 (forbidden) → show permission denied
- [ ] Handle 404 (not found) → show record not found
- [ ] Handle network errors gracefully
- [ ] Show user-friendly error messages

---

## 🎯 8. Key Points to Tell Zencoder

### 1. Endpoint Clarification
**Tell Zencoder:**
> "There is NO `/records/me` endpoint. For patients to get their own records, use `/records/{patientId}` where `{patientId}` is the patient's actual user ID extracted from the JWT token. The backend validates that patients can only access their own records."

### 2. File URL Structure
**Tell Zencoder:**
> "Files are NOT returned as direct URLs. Each record has a `files` array containing objects with a `key` property. To access files, use the backend proxy endpoint `/upload/download/{fileKey}` with Authorization header. Do NOT try to construct Cloudflare URLs directly."

### 3. File Authentication
**Tell Zencoder:**
> "ALL file access requires the `Authorization: Bearer {token}` header. Files are NOT publicly accessible. Configure Glide to use LazyHeaders for images, and add the Authorization header to all OkHttp/Retrofit file download requests."

### 4. Proxy Endpoint Usage
**Tell Zencoder:**
> "Use the backend proxy endpoint `/upload/download/{fileKey}` for ALL file downloads. Pass the complete file key (e.g., 'medical-records/507f.../file.pdf') as the path parameter. The backend will generate a presigned Cloudflare URL internally and proxy the file to the app."

### 5. Response Structure
**Tell Zencoder:**
> "All successful responses follow this structure:
> ```json
> {
>   "success": true,
>   "message": "...",
>   "data": { ... }
> }
> ```
> The actual records are in `data.records` array, and pagination info is in `data.pagination`."

### 6. Patient ID Extraction
**Tell Zencoder:**
> "Extract the patient ID from the decoded JWT token or store it during login. The token payload contains:
> ```json
> {
>   "userId": "507f1f77bcf86cd799439011",
>   "email": "patient@example.com",
>   "role": "patient"
> }
> ```
> Use `userId` as the `{patientId}` in API calls."

---



If you encounter any issues:
- Check backend logs on Render dashboard
- Verify CORS settings if getting CORS errors
- Ensure all requests include Authorization header
- Test endpoints using Postman first

**Backend Repository:** e:\EHR
**Contact:** jeevanpatil.025@gmail.com

---

## ✅ Summary for Zencoder

**Copy-paste this exact specification to Zencoder:**

```
API INTEGRATION SPECIFICATIONS:

1. BASE URL: https://ehr-backend-production.onrender.com/api (prod) or http://10.0.2.2:5000/api (dev)

2. PATIENT RECORDS ENDPOINT:
   - Endpoint: GET /records/{patientId}
   - Method: GET
   - Auth: Required (Bearer token)
   - Patient ID: Use the userId from JWT token (req.user._id)
   - Response: { success: true, data: { records: [...], pagination: {...} } }

3. FILE STRUCTURE:
   - Files are in a "files" array within each record
   - Each file has: key, filename, contentType, size, uploadedAt
   - NO direct fileUrl - must use proxy

4. FILE ACCESS:
   - Endpoint: GET /upload/download/{fileKey}
   - Method: GET
   - Auth: Required (Bearer token in header)
   - Example: GET /upload/download/medical-records/507f.../file.pdf
   - Use this endpoint for ALL file downloads and previews

5. AUTHENTICATION:
   - All requests need: Authorization: Bearer {token}
   - Configure Glide with LazyHeaders for images
   - Add Authorization header to all OkHttp/Retrofit requests
   - Implement auto token refresh on 401 errors

6. ERROR HANDLING:
   - 401: Token expired → refresh or login
   - 403: Permission denied
   - 404: Resource not found
   - All errors: { success: false, message: "...", error: "..." }

7. IMPLEMENTATION PRIORITY:
   a. Setup Retrofit with auth interceptor
   b. Implement patient records list with GET /records/{patientId}
   c. Parse files array from response
   d. Implement file download with GET /upload/download/{fileKey}
   e. Add Authorization header to Glide and file downloaders
   f. Test with patient@test.com / Patient123!
```

---

## 🚨 CRITICAL ERROR FIX: Gson Serialization Conflict

### The Error You're Seeing:
```
java.lang.IllegalArgumentException: Class com.example.medilocker.data.local.entity.MedicalRecord 
declares multiple JSON fields named 'patientId'
```

### Root Cause
Your `MedicalRecord.java` class has **TWO fields** both trying to deserialize the same JSON field `patientId`:
1. A field named `patientId` (probably a String)
2. A field named `patient` with `@SerializedName("patientId")`

Gson cannot handle this and crashes.

### THE FIX

The backend sends `patientId` as a **NESTED OBJECT**, not a string:

```json
{
  "patientId": {
    "_id": "507f...",
    "firstName": "John",
    "lastName": "Doe",
    "email": "john@example.com"
  }
}
```

**Update your MedicalRecord.java:**

```java
public class MedicalRecord {
    @SerializedName("_id")
    private String id;
    
    // ✅ FIXED: patientId is an OBJECT, not a String
    @SerializedName("patientId")
    private PatientInfo patient;  // NOT String patientId!
    
    @SerializedName("createdBy")
    private UserInfo createdBy;  // Also an object!
    
    private String role;
    private String title;
    private String description;
    private String recordType;
    
    @SerializedName("files")
    private List<RecordFile> files = new ArrayList<>();
    
    @SerializedName("isShared")
    private boolean shared;
    
    @SerializedName("sharedWith")
    private List<String> sharedWith = new ArrayList<>();
    
    private String createdAt;
    private String updatedAt;
    
    // Helper method to get patient ID as string
    public String getPatientId() {
        return patient != null ? patient.getId() : null;
    }
    
    public String getPatientName() {
        if (patient != null) {
            return patient.getFirstName() + " " + patient.getLastName();
        }
        return "Unknown";
    }
    
    // Getters and setters...
}
```

**Create PatientInfo.java:**

```java
public class PatientInfo {
    @SerializedName("_id")
    private String id;
    
    @SerializedName("firstName")
    private String firstName;
    
    @SerializedName("lastName")
    private String lastName;
    
    private String email;
    
    // Getters and setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    
    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }
    
    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
}
```

**Create UserInfo.java (for createdBy):**

```java
public class UserInfo {
    @SerializedName("_id")
    private String id;
    
    @SerializedName("firstName")
    private String firstName;
    
    @SerializedName("lastName")
    private String lastName;
    
    private String email;
    private String role;
    
    // Getters and setters...
}
```

**Create RecordFile.java:**

```java
public class RecordFile {
    private String key;  // This is the file path/key for backend proxy
    private String filename;
    
    @SerializedName("contentType")
    private String contentType;
    
    private long size;
    
    @SerializedName("uploadedAt")
    private String uploadedAt;
    
    @SerializedName("_id")
    private String id;
    
    // Getters and setters...
}
```

### Steps to Fix:

1. **Locate the conflicting class:**
   - `com/example/medilocker/data/local/entity/MedicalRecord.java`

2. **Remove ANY field that looks like:**
   ```java
   private String patientId;  // DELETE THIS if it exists
   ```

3. **Make sure patientId field is declared as an object:**
   ```java
   @SerializedName("patientId")
   private PatientInfo patient;  // Nested object
   ```

4. **Do the same for createdBy:**
   ```java
   @SerializedName("createdBy")
   private UserInfo createdBy;  // Also nested object
   ```

5. **Clean and rebuild:**
   ```bash
   ./gradlew clean
   ./gradlew build
   ```

6. **Test again** - records should now load successfully!

---

### Quick Summary for Zencoder:

```
URGENT FIX - Gson Serialization Error:

Your MedicalRecord class has conflicting fields. The backend sends "patientId" as a NESTED OBJECT, 
not a string.

FIX:
1. Remove any "private String patientId;" field
2. Keep only:
   @SerializedName("patientId")
   private PatientInfo patient;  // Object, not String!

3. Create PatientInfo class with: id, firstName, lastName, email
4. Do the same for "createdBy" - it's also an object (UserInfo class)
5. Add helper method:
   public String getPatientId() { 
     return patient != null ? patient.getId() : null; 
   }
6. Clean and rebuild

This fixes the "multiple JSON fields named 'patientId'" error.
```
