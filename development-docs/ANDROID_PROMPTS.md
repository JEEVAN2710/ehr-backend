# Add Blockchain Audit Trail Feature to Android App (Local WiFi)

The EHR backend runs on the same WiFi network at `http://192.168.1.XXX:4000`. It has 3 blockchain API endpoints that require Bearer token auth. Implement the following:

## 1. Allow Cleartext HTTP

- Create `res/xml/network_security_config.xml` that allows cleartext HTTP traffic (for local dev).
- Reference it in `AndroidManifest.xml` via `android:networkSecurityConfig`.
- Update `ApiClient.java` BASE_URL to `http://192.168.1.XXX:4000/` (replace XXX with actual PC IP).

## 2. Add Blockchain API Endpoints to `ApiService.java`

Add these 3 Retrofit GET endpoints (all require auth header, already handled by interceptor):

```
GET api/blockchain/audit/{recordId}   → returns { success, message, data: { recordId, audits: [{ recordId, action, userId, dataHash, timestamp, metadata: { createdBy, role, recordType, title }, txId }], totalAudits } }
GET api/blockchain/verify/{recordId}  → returns { success, message, data: { recordId, isValid, currentHash, storedHash, matches } }
GET api/blockchain/stats              → returns { success, message, data: { totalAudits, blockchainEnabled, network, channel, chaincode } }
```

Create matching response model classes: `BlockchainAuditResponse`, `BlockchainVerifyResponse`, `BlockchainStatsResponse` with inner data classes matching the JSON above.

## 3. Create `BlockchainAuditActivity`

New activity that receives `recordId` via Intent extra and calls all 3 endpoints above. Display:

1. **Integrity Verification Card** — green "✅ Verified" if `isValid==true`, orange "⚠️ Mismatch" otherwise. Show truncated currentHash and storedHash in monospace.
2. **Network Info Card** — show network name, channel, chaincode, total audits from the stats endpoint.
3. **Audit Timeline** — RecyclerView of audit entries. Each item shows: action name (color-coded: CREATE=blue, UPDATE=orange, DELETE=red, ACCESS_GRANTED=green), timestamp, performer name+role from metadata, truncated dataHash and txId in monospace.
4. Empty state when no audits exist.

Use Material Design components (MaterialCardView, MaterialToolbar with back button). Use existing app colors.

## 4. Add Button to Open Blockchain Audit

In the record detail/view screen, add an outlined Material button labeled "🔗 View Blockchain Audit Trail". On click, start `BlockchainAuditActivity` with the record's `_id` as the `recordId` extra.

## 5. (Optional) Dashboard Blockchain Stats Card

Add a small card on dashboard showing "🔗 Blockchain Protected" with audit count from `/api/blockchain/stats`. Show a green dot if `blockchainEnabled==true`.

## Setup Notes

- Backend port is `4000`, server already binds to `0.0.0.0`
- If firewall blocks connection: `netsh advfirewall firewall add rule name="EHR" dir=in action=allow protocol=TCP localport=4000`
- Both phone and PC must be on the same WiFi network
- `BLOCKCHAIN_ENABLED=true` must be set in backend `.env`
