# Fix Share Dialog: Crash on Share + Duration Buttons Not Working

## Context
The MediLocker Android app has a Share All Records feature (`ShareDialogFragment`) that lets patients generate a QR code/share link with a selectable duration (4 Hours, 24 Hours, 7 Days). There are THREE bugs. Bug 3 is the crash — fix it first.

## Bug 1 (CRASH): NullPointerException — Response Field Name Mismatch

**Crash stacktrace:**
```
java.lang.NullPointerException: Attempt to invoke virtual method 'boolean java.lang.String.isEmpty()' on a null object reference
    at com.google.zxing.qrcode.QRCodeWriter.encode(QRCodeWriter.java:54)
    at com.example.medilocker.ui.ShareDialogFragment.generateQRCode(ShareDialogFragment.java:157)
    at com.example.medilocker.ui.ShareDialogFragment.showResult(ShareDialogFragment.java:151)
    at com.example.medilocker.ui.RecordsViewModel$2.onResponse(RecordsViewModel.java:113)
```

**Files:**
- `app/src/main/java/com/example/medilocker/data/remote/api/MedicalRecordsApi.java` (lines 28-33)

**Root Cause:** The Android `QRShareResponse` model has fields named `shareUrl` and `shareToken`, but the backend Node.js API returns `shareLink` and `token`. Gson can't map them, so `shareUrl` is always `null`, which gets passed to `generateQRCode()` and crashes ZXing.

Backend response (from `recordController.js` `generateShareAllToken`):
```json
{
  "success": true,
  "data": {
    "token": "abc123...",
    "expiresAt": "2026-03-20T...",
    "shareLink": "http://host/shared/all/abc123..."
  }
}
```

Android model expects:
```java
class QRShareResponse {
    public String shareToken;  // ❌ Backend sends "token"
    public String shareUrl;    // ❌ Backend sends "shareLink"
    public String expiresAt;   // ✅ matches
    public boolean success;
}
```

**Fix:** Rename the fields in `QRShareResponse` to match the backend JSON, and use `@SerializedName` for clarity:

```java
import com.google.gson.annotations.SerializedName;

class QRShareResponse {
    @SerializedName("token")
    public String token;

    @SerializedName("shareLink")
    public String shareLink;

    public String expiresAt;
    public boolean success;
}
```

Then update `ShareDialogFragment.java` line 122 to use the new field names:
```java
// Change from:
showResult(response.shareUrl, response.expiresAt);
// To:
showResult(response.shareLink, response.expiresAt);
```

Also add a null-safety check in `generateQRCode()` at line 154:
```java
private void generateQRCode(String text) {
    if (text == null || text.isEmpty()) {
        Toast.makeText(requireContext(), "Share link not available", Toast.LENGTH_SHORT).show();
        return;
    }
    // ... rest of method unchanged
}
```

---

## Bug 2: Duration Buttons Not Clickable / No Visual Feedback

**Files:**
- `app/src/main/res/layout/dialog_share_record.xml`

**Root Cause:** The three duration buttons (`btn_duration_4h`, `btn_duration_24h`, `btn_duration_7d`) have `style="@style/Widget.MaterialComponents.Button.TextButton"` which **overrides** the custom `android:background="@drawable/bg_duration_button"`. The Material button style replaces the background with its own `MaterialShapeDrawable`, so the custom state-list drawable with `state_selected` never shows.

**Fix:** Add `app:backgroundTint="@null"` to all three duration buttons (the "Generate QR Code" button already does this correctly). Example for one button:

```xml
<Button
    android:id="@+id/btn_duration_4h"
    android:layout_width="0dp"
    android:layout_height="56dp"
    android:layout_weight="1"
    android:background="@drawable/bg_duration_button"
    android:text="4 Hours"
    android:textAllCaps="false"
    android:textColor="@color/dash_text_primary"
    style="@style/Widget.MaterialComponents.Button.TextButton"
    app:backgroundTint="@null"/>
```

Apply the same `app:backgroundTint="@null"` to all three buttons.

---

## Bug 3: API Request Body Field Mismatch

**Files:**
- `app/src/main/java/com/example/medilocker/ui/RecordsViewModel.java` (line 103-124)
- `app/src/main/java/com/example/medilocker/data/remote/api/MedicalRecordsApi.java` (line 84-85)
- `app/src/main/java/com/example/medilocker/ui/ShareDialogFragment.java`

**Root Cause:** The app sends `{"expiresIn": 24}` (integer) but the backend expects `{"duration": "24h"}` (string).

**Fix in `ShareDialogFragment.java`:** Change duration from int to String:
```java
private String selectedDuration = "24h";

private void setupDurationButtons() {
    binding.btnDuration4h.setOnClickListener(v -> selectDuration("4h", binding.btnDuration4h));
    binding.btnDuration24h.setOnClickListener(v -> selectDuration("24h", binding.btnDuration24h));
    binding.btnDuration7d.setOnClickListener(v -> selectDuration("7d", binding.btnDuration7d));
    selectDuration("24h", binding.btnDuration24h);
}

private void selectDuration(String duration, View button) {
    selectedDuration = duration;
    // ... rest same
}
```

And update the Generate button click:
```java
viewModel.generateAllRecordsQR(selectedDuration);
```

**Fix in `RecordsViewModel.java`:** Change parameter type and request key:
```java
public void generateAllRecordsQR(String duration) {
    isLoading.setValue(true);
    java.util.Map<String, String> request = new java.util.HashMap<>();
    request.put("duration", duration);
    // ... rest same
}
```

**Fix in `MedicalRecordsApi.java`:** Change Map type:
```java
@POST("records/share-all")
Call<BaseApiResponse<QRShareResponse>> generateQRShareLink(@Body Map<String, String> request);
```

---

## Summary of All Files to Edit
1. `app/src/main/java/com/example/medilocker/data/remote/api/MedicalRecordsApi.java` — Rename `QRShareResponse` fields from `shareUrl`→`shareLink` and `shareToken`→`token` (with `@SerializedName`). Change `Map<String, Integer>` → `Map<String, String>` for `generateQRShareLink`.
2. `app/src/main/java/com/example/medilocker/ui/ShareDialogFragment.java` — Update field references (`response.shareLink`), add null check in `generateQRCode()`, change `selectedDurationHours` (int) to `selectedDuration` (String, values: "4h"/"24h"/"7d").
3. `app/src/main/java/com/example/medilocker/ui/RecordsViewModel.java` — Change `generateAllRecordsQR(int)` → `generateAllRecordsQR(String)` and fix request key from `"expiresIn"` → `"duration"`.
4. `app/src/main/res/layout/dialog_share_record.xml` — Add `app:backgroundTint="@null"` on all 3 duration buttons.
