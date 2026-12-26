# Hyperledger Fabric for EHR - Complete Implementation Guide

## 🎯 Overview

Your panel requires **Hyperledger Fabric** (not Ganache, not Polygon). This guide sets up a working Hyperledger Fabric network for your EHR audit trail.

**What we're building:**
- ✅ Hyperledger Fabric test network (single organization)
- ✅ Medical Audit Trail chaincode (smart contract)
- ✅ Integration with your Node.js backend
- ✅ CLI commands for panel demonstration
- ✅ 100% FREE (runs locally on Ubuntu/WSL)

**Time Required:** 4-6 hours (one focused session)

---

## Prerequisites

### System Requirements

**Option 1: Windows with WSL2 (Recommended)**
```bash
# Check if WSL2 is installed
wsl --list --verbose

# If not installed, run in PowerShell (Admin):
wsl --install -d Ubuntu-22.04
```

**Option 2: Ubuntu Linux (Native)**
- Ubuntu 20.04 or 22.04 LTS

**Minimum Specs:**
- 8GB RAM
- 20GB free disk space
- Stable internet connection

---

## Phase 1: Install Prerequisites (30 minutes)

### Step 1: Install Docker

**On WSL2/Ubuntu:**
```bash
# Update system
sudo apt-get update
sudo apt-get upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add user to docker group
sudo usermod -aG docker $USER

# Start Docker
sudo service docker start

# Verify
docker --version
docker ps
```

**Expected:** `Docker version 24.0.x`

---

### Step 2: Install Docker Compose

```bash
# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.23.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose

sudo chmod +x /usr/local/bin/docker-compose

# Verify
docker-compose --version
```

**Expected:** `Docker Compose version v2.23.0`

---

### Step 3: Install Go

```bash
# Download Go 1.21
cd ~
wget https://go.dev/dl/go1.21.5.linux-amd64.tar.gz

# Extract
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf go1.21.5.linux-amd64.tar.gz

# Add to PATH
echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
echo 'export GOPATH=$HOME/go' >> ~/.bashrc
source ~/.bashrc

# Verify
go version
```

**Expected:** `go version go1.21.5`

---

### Step 4: Install Node.js (if not already)

```bash
# Install Node.js 18
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Verify
node --version
npm --version
```

---

## Phase 2: Install Hyperledger Fabric (20 minutes)

### Step 5: Install Fabric Samples

```bash
# Create fabric directory
mkdir -p ~/fabric
cd ~/fabric

# Download Fabric samples, binaries, and Docker images
curl -sSLO https://raw.githubusercontent.com/hyperledger/fabric/main/scripts/install-fabric.sh && chmod +x install-fabric.sh

# Install Fabric 2.5 (LTS)
./install-fabric.sh docker samples binary

# This downloads:
# - fabric-samples (example networks)
# - Hyperledger Fabric Docker images
# - Binary tools (peer, orderer, configtxgen, etc.)
```

**Wait time:** 10-15 minutes (downloads ~2GB)

---

### Step 6: Add Fabric Binaries to PATH

```bash
# Add to PATH
echo 'export PATH=$PATH:~/fabric/fabric-samples/bin' >> ~/.bashrc
source ~/.bashrc

# Verify
peer version
orderer version
```

**Expected:** Version information displayed

---

## Phase 3: Test Network Setup (15 minutes)

### Step 7: Start Test Network

```bash
# Navigate to test network
cd ~/fabric/fabric-samples/test-network

# Start the network (1 orderer, 2 peers)
./network.sh up

# Create a channel
./network.sh createChannel -c ehrchannel

# Verify
docker ps
```

**You should see:**
- `orderer.example.com`
- `peer0.org1.example.com`
- `peer0.org2.example.com`

**Success!** Your Hyperledger Fabric network is running.

---

## Phase 4: Create Medical Audit Chaincode (45 minutes)

### Step 8: Create Chaincode Directory

```bash
# Navigate to chaincode directory
cd ~/fabric/fabric-samples/chaincode

# Create medical-audit directory
mkdir -p medical-audit/go
cd medical-audit/go
```

---

### Step 9: Initialize Go Module

```bash
# Initialize Go module
go mod init medical-audit

# Create main chaincode file
touch medical-audit.go
```

---

### Step 10: Write Chaincode

**Edit `medical-audit.go`:**

```go
package main

import (
	"encoding/json"
	"fmt"
	"time"

	"github.com/hyperledger/fabric-contract-api-go/contractapi"
)

// MedicalAuditContract defines the smart contract
type MedicalAuditContract struct {
	contractapi.Contract
}

// AuditEntry represents an audit log entry
type AuditEntry struct {
	RecordID   string    `json:"recordId"`
	Action     string    `json:"action"`
	UserID     string    `json:"userId"`
	UserEmail  string    `json:"userEmail"`
	DataHash   string    `json:"dataHash"`
	Timestamp  time.Time `json:"timestamp"`
	Metadata   string    `json:"metadata"`
}

// InitLedger initializes the chaincode
func (c *MedicalAuditContract) InitLedger(ctx contractapi.TransactionContextInterface) error {
	fmt.Println("Medical Audit Trail Chaincode Initialized")
	return nil
}

// LogAudit logs a new audit entry
func (c *MedicalAuditContract) LogAudit(ctx contractapi.TransactionContextInterface, recordID string, action string, userID string, userEmail string, dataHash string, metadata string) error {
	
	// Create audit entry
	audit := AuditEntry{
		RecordID:  recordID,
		Action:    action,
		UserID:    userID,
		UserEmail: userEmail,
		DataHash:  dataHash,
		Timestamp: time.Now(),
		Metadata:  metadata,
	}

	// Generate unique key
	auditKey := fmt.Sprintf("AUDIT_%s_%d", recordID, time.Now().UnixNano())

	// Convert to JSON
	auditJSON, err := json.Marshal(audit)
	if (err != nil) {
		return fmt.Errorf("failed to marshal audit: %v", err)
	}

	// Store on ledger
	err = ctx.GetStub().PutState(auditKey, auditJSON)
	if err != nil {
		return fmt.Errorf("failed to put audit on ledger: %v", err)
	}

	// Create index for queries
	indexKey, err := ctx.GetStub().CreateCompositeKey("recordId~auditKey", []string{recordID, auditKey})
	if err != nil {
		return fmt.Errorf("failed to create composite key: %v", err)
	}

	value := []byte{0x00}
	err = ctx.GetStub().PutState(indexKey, value)
	if err != nil {
		return fmt.Errorf("failed to put index: %v", err)
	}

	fmt.Printf("✅ Audit logged: %s for record %s\n", action, recordID)
	return nil
}

// GetRecordAudits retrieves all audits for a specific record
func (c *MedicalAuditContract) GetRecordAudits(ctx contractapi.TransactionContextInterface, recordID string) ([]*AuditEntry, error) {
	
	// Query by composite key
	resultsIterator, err := ctx.GetStub().GetStateByPartialCompositeKey("recordId~auditKey", []string{recordID})
	if err != nil {
		return nil, fmt.Errorf("failed to get audits: %v", err)
	}
	defer resultsIterator.Close()

	var audits []*AuditEntry

	for resultsIterator.HasNext() {
		responseRange, err := resultsIterator.Next()
		if err != nil {
			return nil, err
		}

		// Extract audit key from composite key
		_, compositeKeyParts, err := ctx.GetStub().SplitCompositeKey(responseRange.Key)
		if err != nil {
			return nil, err
		}

		auditKey := compositeKeyParts[1]

		// Get audit data
		auditJSON, err := ctx.GetStub().GetState(auditKey)
		if err != nil {
			return nil, fmt.Errorf("failed to read audit: %v", err)
		}

		var audit AuditEntry
		err = json.Unmarshal(auditJSON, &audit)
		if err != nil {
			return nil, err
		}

		audits = append(audits, &audit)
	}

	return audits, nil
}

// GetAudit retrieves a specific audit entry
func (c *MedicalAuditContract) GetAudit(ctx contractapi.TransactionContextInterface, auditKey string) (*AuditEntry, error) {
	
	auditJSON, err := ctx.GetStub().GetState(auditKey)
	if err != nil {
		return nil, fmt.Errorf("failed to read audit: %v", err)
	}
	if auditJSON == nil {
		return nil, fmt.Errorf("audit not found: %s", auditKey)
	}

	var audit AuditEntry
	err = json.Unmarshal(auditJSON, &audit)
	if err != nil {
		return nil, err
	}

	return &audit, nil
}

// VerifyIntegrity checks if the current hash matches stored hash
func (c *MedicalAuditContract) VerifyIntegrity(ctx contractapi.TransactionContextInterface, recordID string, currentHash string) (bool, error) {
	
	// Get all audits for record
	audits, err := c.GetRecordAudits(ctx, recordID)
	if err != nil {
		return false, err
	}

	if len(audits) == 0 {
		return false, fmt.Errorf("no audits found for record: %s", recordID)
	}

	// Get latest audit (last in array)
	latestAudit := audits[len(audits)-1]

	// Compare hashes
	return latestAudit.DataHash == currentHash, nil
}

// GetAllAudits returns all audit entries (for admin)
func (c *MedicalAuditContract) GetAllAudits(ctx contractapi.TransactionContextInterface) ([]*AuditEntry, error) {
	
	resultsIterator, err := ctx.GetStub().GetStateByRange("AUDIT_", "AUDIT_~")
	if err != nil {
		return nil, err
	}
	defer resultsIterator.Close()

	var audits []*AuditEntry

	for resultsIterator.HasNext() {
		responseRange, err := resultsIterator.Next()
		if err != nil {
			return nil, err
		}

		var audit AuditEntry
		err = json.Unmarshal(responseRange.Value, &audit)
		if err != nil {
			return nil, err
		}

		audits = append(audits, &audit)
	}

	return audits, nil
}

func main() {
	chaincode, err := contractapi.NewChaincode(&MedicalAuditContract{})
	if err != nil {
		fmt.Printf("Error creating medical audit chaincode: %v\n", err)
		return
	}

	if err := chaincode.Start(); err != nil {
		fmt.Printf("Error starting medical audit chaincode: %v\n", err)
	}
}
```

---

### Step 11: Install Dependencies

```bash
# Get Fabric contract API
go get github.com/hyperledger/fabric-contract-api-go

# Tidy dependencies
go mod tidy

# Vendor dependencies (required for deployment)
go mod vendor
```

---

## Phase 5: Deploy Chaincode (20 minutes)

### Step 12: Package Chaincode

```bash
# Go to test network
cd ~/fabric/fabric-samples/test-network

# Set environment variables
export PATH=$PATH:~/fabric/fabric-samples/bin
export FABRIC_CFG_PATH=~/fabric/fabric-samples/config

# Package the chaincode
peer lifecycle chaincode package medical-audit.tar.gz \
  --path ../chaincode/medical-audit/go \
  --lang golang \
  --label medical-audit_1.0
```

**Expected:** `medical-audit.tar.gz` created

---

### Step 13: Install Chaincode on Peers

**Install on Org1 Peer:**
```bash
# Set environment for Org1
export CORE_PEER_TLS_ENABLED=true
export CORE_PEER_LOCALMSPID="Org1MSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp
export CORE_PEER_ADDRESS=localhost:7051

# Install chaincode
peer lifecycle chaincode install medical-audit.tar.gz
```

**Install on Org2 Peer:**
```bash
# Set environment for Org2
export CORE_PEER_LOCALMSPID="Org2MSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/org2.example.com/users/Admin@org2.example.com/msp
export CORE_PEER_ADDRESS=localhost:9051

# Install chaincode
peer lifecycle chaincode install medical-audit.tar.gz
```

**Save the Package ID from output!**
Example: `medical-audit_1.0:abc123...`

---

### Step 14: Approve Chaincode

```bash
# Query installed chaincode to get package ID
peer lifecycle chaincode queryinstalled

# Copy the Package ID from output
export CC_PACKAGE_ID=medical-audit_1.0:YOUR_PACKAGE_ID_HERE

# Approve for Org2
peer lifecycle chaincode approveformyorg \
  -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
  --channelID ehrchannel \
  --name medical-audit \
  --version 1.0 \
  --package-id $CC_PACKAGE_ID \
  --sequence 1 \
  --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem"

# Switch to Org1
export CORE_PEER_LOCALMSPID="Org1MSP"
export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp
export CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt
export CORE_PEER_ADDRESS=localhost:7051

# Approve for Org1
peer lifecycle chaincode approveformyorg \
  -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
  --channelID ehrchannel \
  --name medical-audit \
  --version 1.0 \
  --package-id $CC_PACKAGE_ID \
  --sequence 1 \
  --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem"
```

---

### Step 15: Commit Chaincode

```bash
# Check commit readiness
peer lifecycle chaincode checkcommitreadiness \
  --channelID ehrchannel \
  --name medical-audit \
  --version 1.0 \
  --sequence 1 \
  --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem"

# Commit chaincode
peer lifecycle chaincode commit \
  -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
  --channelID ehrchannel \
  --name medical-audit \
  --version 1.0 \
  --sequence 1 \
  --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" \
  --peerAddresses localhost:7051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" \
  --peerAddresses localhost:9051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt"

# Verify deployment
peer lifecycle chaincode querycommitted --channelID ehrchannel --name medical-audit
```

**✅ Success!** Chaincode is deployed and active.

---

## Phase 6: Test Chaincode (15 minutes)

### Step 16: Initialize Chaincode

```bash
# Initialize
peer chaincode invoke \
  -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
  --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" \
  -C ehrchannel -n medical-audit \
  --peerAddresses localhost:7051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" \
  --peerAddresses localhost:9051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" \
  -c '{"function":"InitLedger","Args":[]}'
```

---

### Step 17: Test LogAudit

```bash
# Log a test audit
peer chaincode invoke \
  -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
  --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" \
  -C ehrchannel -n medical-audit \
  --peerAddresses localhost:7051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" \
  --peerAddresses localhost:9051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" \
  -c '{"function":"LogAudit","Args":["REC001","CREATE","USER123","doctor@hospital.com","0xabc123hash","Created blood test record"]}'
```

---

### Step 18: Query Audits

```bash
# Get audits for a record
peer chaincode query \
  -C ehrchannel -n medical-audit \
  -c '{"function":"GetRecordAudits","Args":["REC001"]}'
```

**Expected:** JSON array with audit entry

---

## Phase 7: Node.js Backend Integration (30 minutes)

### Step 19: Install Fabric SDK

```bash
# In your EHR backend directory
cd /mnt/e/EHR  # or wherever your Windows E: drive is mounted in WSL

# Install Fabric SDK
npm install fabric-network fabric-ca-client
```

---

### Step 20: Create Fabric Service

**Create `src/services/fabricService.js`:**

```javascript
import { Gateway, Wallets } from 'fabric-network';
import FabricCAServices from 'fabric-ca-client';
import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';
import crypto from 'crypto';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Configuration
const CHANNEL_NAME = 'ehrchannel';
const CHAINCODE_NAME = 'medical-audit';
const FABRIC_SAMPLES_PATH = process.env.FABRIC_SAMPLES_PATH || 
  path.join(process.env.HOME, 'fabric', 'fabric-samples');

const ORG1_MSP_ID = 'Org1MSP';
const ORG1_PEER = 'peer0.org1.example.com';

let gateway;
let contract;
let wallet;

/**
 * Initialize Fabric connection
 */
export const initFabric = async () => {
  try {
    // Create wallet
    const walletPath = path.join(__dirname, '../../wallet');
    wallet = await Wallets.newFileSystemWallet(walletPath);

    // Check if identity exists
    const identity = await wallet.get('appUser');
    if (!identity) {
      console.log('ℹ️  Creating appUser identity...');
      await enrollUser();
    }

    // Load connection profile
    const ccpPath = path.join(
      FABRIC_SAMPLES_PATH,
      'test-network',
      'organizations',
      'peerOrganizations',
      'org1.example.com',
      'connection-org1.json'
    );
    const ccp = JSON.parse(fs.readFileSync(ccpPath, 'utf8'));

    // Connect to gateway
    gateway = new Gateway();
    await gateway.connect(ccp, {
      wallet,
      identity: 'appUser',
      discovery: { enabled: true, asLocalhost: true }
    });

    // Get network and contract
    const network = await gateway.getNetwork(CHANNEL_NAME);
    contract = network.getContract(CHAINCODE_NAME);

    console.log('✅ Hyperledger Fabric connected');
    console.log(`   Channel: ${CHANNEL_NAME}`);
    console.log(`   Chaincode: ${CHAINCODE_NAME}`);
    
    return true;
  } catch (error) {
    console.error('❌ Fabric connection failed:', error.message);
    return false;
  }
};

/**
 * Enroll application user
 */
async function enrollUser() {
  const ccpPath = path.join(
    FABRIC_SAMPLES_PATH,
    'test-network',
    'organizations',
    'peerOrganizations',
    'org1.example.com',
    'connection-org1.json'
  );
  const ccp = JSON.parse(fs.readFileSync(ccpPath, 'utf8'));

  const caInfo = ccp.certificateAuthorities['ca.org1.example.com'];
  const caTLSCACerts = caInfo.tlsCACerts.pem;
  const ca = new FabricCAServices(caInfo.url, { trustedRoots: caTLSCACerts, verify: false }, caInfo.caName);

  // Load admin identity
  const adminPath = path.join(
    FABRIC_SAMPLES_PATH,
    'test-network',
    'organizations',
    'peerOrganizations',
    'org1.example.com',
    'users',
    'Admin@org1.example.com',
    'msp'
  );

  const adminCert = fs.readFileSync(path.join(adminPath, 'signcerts', 'cert.pem')).toString();
  const adminKey = fs.readFileSync(path.join(adminPath, 'keystore', fs.readdirSync(path.join(adminPath, 'keystore'))[0])).toString();

  const adminIdentity = {
    credentials: {
      certificate: adminCert,
      privateKey: adminKey,
    },
    mspId: ORG1_MSP_ID,
    type: 'X.509',
  };

  await wallet.put('admin', adminIdentity);

  const adminUser = await wallet.get('admin');
  const provider = wallet.getProviderRegistry().getProvider(adminUser.type);
  const adminUserContext = await provider.getUserContext(adminUser, 'admin');

  // Enroll app user
  const secret = await ca.register({
    affiliation: 'org1.department1',
    enrollmentID: 'appUser',
    role: 'client'
  }, adminUserContext);

  const enrollment = await ca.enroll({
    enrollmentID: 'appUser',
    enrollmentSecret: secret
  });

  const userIdentity = {
    credentials: {
      certificate: enrollment.certificate,
      privateKey: enrollment.key.toBytes(),
    },
    mspId: ORG1_MSP_ID,
    type: 'X.509',
  };

  await wallet.put('appUser', userIdentity);
  console.log('✅ User appUser enrolled');
}

/**
 * Generate SHA-256 hash
 */
export const generateHash = (data) => {
  const jsonString = JSON.stringify(data);
  return crypto.createHash('sha256').update(jsonString).digest('hex');
};

/**
 * Log audit to blockchain
 */
export const logAudit = async (recordId, action, userId, userEmail, data, metadata = {}) => {
  if (!contract) {
    return { success: false, error: 'Fabric not initialized' };
  }

  try {
    const dataHash = generateHash(data);
    const metadataString = JSON.stringify(metadata);

    await contract.submitTransaction(
      'LogAudit',
      recordId.toString(),
      action,
      userId.toString(),
      userEmail,
      dataHash,
      metadataString
    );

    console.log(`📝 Audit logged: ${action} for record ${recordId}`);

    return {
      success: true,
      message: 'Audit logged successfully'
    };
  } catch (error) {
    console.error('❌ Audit logging failed:', error.message);
    return {
      success: false,
      error: error.message
    };
  }
};

/**
 * Get record audits
 */
export const getRecordAudits = async (recordId) => {
  if (!contract) {
    return { success: false, error: 'Fabric not initialized' };
  }

  try {
    const result = await contract.evaluateTransaction('GetRecordAudits', recordId.toString());
    const audits = JSON.parse(result.toString());

    return {
      success: true,
      audits
    };
  } catch (error) {
    console.error('❌ Failed to get audits:', error.message);
    return {
      success: false,
      error: error.message
    };
  }
};

/**
 * Verify integrity
 */
export const verifyIntegrity = async (recordId, currentData) => {
  if (!contract) {
    return { success: false, error: 'Fabric not initialized' };
  }

  try {
    const currentHash = generateHash(currentData);
    const result = await contract.evaluateTransaction('VerifyIntegrity', recordId.toString(), currentHash);
    const isValid = result.toString() === 'true';

    return {
      success: true,
      isValid,
      currentHash
    };
  } catch (error) {
    return {
      success: false,
      error: error.message
    };
  }
};

/**
 * Disconnect
 */
export const disconnect = async () => {
  if (gateway) {
    gateway.disconnect();
  }
};

export default {
  initFabric,
  logAudit,
  getRecordAudits,
  verifyIntegrity,
  generateHash,
  disconnect
};
```

---

### Step 21: Update Environment Variables

**Add to `.env`:**
```bash
# Hyperledger Fabric Configuration
FABRIC_SAMPLES_PATH=/home/YOUR_USERNAME/fabric/fabric-samples
BLOCKCHAIN_TYPE=fabric
BLOCKCHAIN_ENABLED=true
```

Replace `YOUR_USERNAME` with your actual Ubuntu/WSL username.

---

### Step 22: Update App.js

**Edit `src/app.js`:**
```javascript
import { initFabric } from './services/fabricService.js';

// Add after imports
(async () => {
  console.log('\n🔗 Initializing Hyperledger Fabric...');
  await initFabric();
})();
```

---

### Step 23: Integrate with Record Controller

**Edit `src/controllers/recordController.js`:**
```javascript
import { logAudit } from '../services/fabricService.js';

export const createRecord = async (req, res) => {
  try {
    // ... existing record creation ...
    const record = await MedicalRecord.create({...});

    // Log to Fabric blockchain
    logAudit(
      record._id,
      'CREATE',
      req.user._id,
      req.user.email,
      {
        title: record.title,
        description: record.description,
        patientId: record.patientId.toString(),
        recordType: record.recordType
      },
      {
        createdBy: req.user.email,
        role: req.user.role
      }
    ).catch(err => console.error('Blockchain error:', err));

    res.status(201).json({
      success: true,
      message: 'Record created successfully',
      record
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
```

---

## Phase 8: Panel Demonstration Script

### Demo Commands

**1. Show Network is Running:**
```bash
docker ps
```
Show containers: orderer, peers

**2. Query All Audits:**
```bash
cd ~/fabric/fabric-samples/test-network

peer chaincode query \
  -C ehrchannel -n medical-audit \
  -c '{"function":"GetAllAudits","Args":[]}'
```

**3. Query Specific Record:**
```bash
peer chaincode query \
  -C ehrchannel -n medical-audit \
  -c '{"function":"GetRecordAudits","Args":["YOUR_RECORD_ID"]}'
```

**4. Show Docker Logs:**
```bash
docker logs peer0.org1.example.com
```

---

## Panel Presentation (2 minutes)

**Script:**
```
"We've implemented Hyperledger Fabric, an enterprise-grade permissioned blockchain,
for our EHR audit trail system. 

[Show Docker containers running]
This is our live Fabric network with an orderer node and two peer nodes.

[Run query command]
Our chaincode - the smart contract written in Go - logs every medical record
operation: creations, updates, and shares. Each entry includes a cryptographic
hash, user details, and timestamp.

[Show query results]
Here you can see the immutable audit trail. Unlike public blockchains,
Hyperledger Fabric provides us with:
- Permissioned access control
- Private transactions
- Enterprise-grade performance
- No cryptocurrency costs

The chaincode is deployed on our test network, integrated with our Node.js
backend, and fully functional. Every record operation automatically logs
to the blockchain."
```

---

## Quick Reference Commands

**Start Network:**
```bash
cd ~/fabric/fabric-samples/test-network
./network.sh up createChannel -c ehrchannel
```

**Stop Network:**
```bash
./network.sh down
```

**View Logs:**
```bash
docker logs peer0.org1.example.com
docker logs orderer.example.com
```

**Query Chaincode:**
```bash
peer chaincode query \
  -C ehrchannel -n medical-audit \
  -c '{"function":"GetAllAudits","Args":[]}'
```

---

## Success Checklist

- [ ] WSL2/Ubuntu installed
- [ ] Docker and Docker Compose installed
- [ ] Go 1.21+ installed
- [ ] Fabric samples downloaded
- [ ] Test network running
- [ ] Chaincode written and deployed
- [ ] Node.js SDK integrated
- [ ] Backend connecting to Fabric
- [ ] Test audits logged successfully
- [ ] Demo commands working

---

## Troubleshooting

### Issue: Docker permission denied
```bash
sudo usermod -aG docker $USER
# Restart WSL
wsl --shutdown
# Start WSL again
```

### Issue: Chaincode won't install
```bash
# Check Go vendor
cd ~/fabric/fabric-samples/chaincode/medical-audit/go
go mod vendor

# Rebuild package
cd ~/fabric/fabric-samples/test-network
peer lifecycle chaincode package medical-audit.tar.gz \
  --path ../chaincode/medical-audit/go \
  --lang golang \
  --label medical-audit_1.0
```

### Issue: Peer command not found
```bash
export PATH=$PATH:~/fabric/fabric-samples/bin
```

---

## Panel Q&A

**Q: Why Hyperledger Fabric?**
> "Hyperledger Fabric provides enterprise-grade permissioned blockchain with privacy controls, suitable for healthcare where data confidentiality is critical. Unlike public blockchains, Fabric allows us to control who can access the network and data."

**Q: How is this different from Ganache?**
> "Ganache is a local Ethereum simulator. Hyperledger Fabric is an enterprise production-grade framework designed specifically for business networks. Fabric provides permissioned access, private transactions, and doesn't require cryptocurrency."

**Q: Can you show it working?**
> [Run docker ps, show containers]
> [Run audit query, show results]
> "Here's our live network and actual audit trails stored on the blockchain."

---

## Congratulations! 🎉

You now have a working Hyperledger Fabric blockchain integrated with your EHR system!
