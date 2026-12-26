# How to Run the EHR Project (Backend + Blockchain + Android)

## Prerequisites

- **Node.js** installed on Windows
- **WSL 2** with Docker installed (for Hyperledger Fabric)
- **Android Studio** (for the MediLocker Android app)
- PC and phone on the **same WiFi network**

---

## Step 1: Start Hyperledger Fabric Network (WSL)

Open **WSL terminal** and run:

```bash
cd /home/jeevan/fabric/fabric-samples/test-network
bash /mnt/e/EHR/deploy_all.sh
```

This does everything:
- Starts Fabric Docker containers (orderer, peers, CAs)
- Creates `ehrchannel` and joins peers
- Installs, approves & commits the `medical-audit` chaincode
- Starts the chaincode container
- Runs InitLedger and test audit

**Wait for `✅ DEPLOYMENT COMPLETE!`** before proceeding.

### If Fabric is already running (restart CC only):

```bash
bash /mnt/e/EHR/start_cc_test.sh
```

### Verify containers are up:

```bash
docker ps --format "table {{.Names}}\t{{.Status}}"
```

You should see: `peer0.org1.example.com`, `peer0.org2.example.com`, `orderer.example.com`, `medical-audit-cc` — all **Up**.

---

## Step 2: Start Backend Server (Windows PowerShell)

```powershell
cd e:\EHR
npm start
```

You should see:
```
✓ Connected to MongoDB
✅ Email service ready
🔗 Initializing blockchain...
✓ Server is running on http://localhost:4000
✓ Environment: development
```

The server binds to `0.0.0.0:4000` — accessible from any device on your WiFi.

### Key `.env` settings (already configured):

| Variable | Value |
|----------|-------|
| `BLOCKCHAIN_ENABLED` | `true` |
| `FABRIC_CHANNEL_NAME` | `ehrchannel` |
| `FABRIC_CHAINCODE_NAME` | `medical-audit` |

---

## Step 3: Start Frontend App (Windows PowerShell)

Open a **NEW PowerShell window**:

```powershell
cd e:\EHR\frontend
npm run dev
```

You should see:
```
  VITE v5.x.x  ready in xxx ms
  ➜  Local:   http://localhost:5173/
  ➜  Network: use --host to expose
```

You can now open your browser and go to `http://localhost:5173` to test the Web Dashboard.

---

## Step 4: Allow Firewall (one-time)

Run in **PowerShell as Administrator**:

```powershell
netsh advfirewall firewall add rule name="EHR Backend" dir=in action=allow protocol=TCP localport=4000
```

---

## Step 4: Find Your PC's WiFi IP

```powershell
ipconfig
```

Look for **Wireless LAN adapter Wi-Fi** → **IPv4 Address** (e.g. `10.60.182.170`).

---

## Step 5: Update Android App's API URL

Edit `Constants.java` in the Android project:

**File:** `app/src/main/java/com/example/medilocker/util/Constants.java`

```java
public static final String LOCAL_BASE_URL = "http://<YOUR_PC_IP>:4000/";
```

Replace `<YOUR_PC_IP>` with the IP from Step 4.

Make sure `IS_PRODUCTION = false`.

---

## Step 6: Build & Run Android App

1. Connect phone via USB or use wireless debugging
2. In Android Studio: **Run → Run 'app'**
3. Make sure phone is on **same WiFi** as PC

---

## Step 7: Test Blockchain Feature

1. Log in to the app
2. Open any medical record
3. Tap **"View Blockchain Audit Trail"**
4. You should see the integrity verification + audit timeline

---

## Quick Test (Backend API from browser/phone)

Open in phone browser to verify connectivity:

```
http://<YOUR_PC_IP>:4000/api/blockchain/stats
```

Expected response:
```json
{"success": true, "data": {"totalAudits": 1, "blockchainEnabled": true, "network": "Hyperledger Fabric v2.5", "channel": "ehrchannel", "chaincode": "medical-audit"}}
```

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `ECONNREFUSED` on phone | Check firewall rule (Step 3), verify both on same WiFi |
| Blockchain shows "disabled" | Check `BLOCKCHAIN_ENABLED=true` in `.env` |
| Empty audit trail | Records need to be created/modified after blockchain is enabled |
| `npm start` fails with MongoDB error | Check internet connection (MongoDB Atlas is cloud-hosted) |
| Fabric containers not starting | Run `docker ps` in WSL, restart with `deploy_all.sh` |
| Phone can't reach backend | Run `ipconfig` to check if IP changed, update `Constants.java` |

---

## Stop Everything

```powershell
# Stop backend (Ctrl+C in the terminal running npm start)

# Stop Fabric (in WSL):
cd /home/jeevan/fabric/fabric-samples/test-network
docker-compose -f compose/compose-test-net.yaml down
docker rm -f medical-audit-cc
```


View All Blockchain Containers
bash
# See all running containers

docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
# See ALL containers (including stopped ones)

docker ps -a --format "table {{.Names}}\t{{.Status}}"
📋 View Container Logs
bash
# Peer1 logs
docker logs peer0.org1.example.com
# Peer2 logs
docker logs peer0.org2.example.com
# Orderer logs
docker logs orderer.example.com
# Chaincode container logs
docker logs medical-audit-cc
# Follow logs in real-time (add -f)
docker logs -f peer0.org1.example.com
🔗 Check Channel & Chaincode Status
bash
# List channels joined by Org1 peer
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer channel list
# Get channel info (block height, current block hash)
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer channel getinfo -c ehrchannel
🛑 Stop / Start / Restart
bash
# Stop all Fabric containers
docker stop peer0.org1.example.com peer0.org2.example.com orderer.example.com medical-audit-cc
# Start them back up
docker start peer0.org1.example.com peer0.org2.example.com orderer.example.com medical-audit-cc
# Full teardown
cd /home/jeevan/fabric/fabric-samples/test-network
docker-compose -f compose/compose-test-net.yaml down
docker rm -f medical-audit-cc
📊 Resource Usage
bash
# See CPU/memory usage of all containers
docker stats --no-stream