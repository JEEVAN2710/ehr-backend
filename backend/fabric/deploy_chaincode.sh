#!/bin/bash
# Hyperledger Fabric Chaincode Deployment Script
# Run this in WSL as root from: /home/jeevan/fabric/fabric-samples/test-network
#
# Prerequisites:
# - All 3 containers must be running (orderer, peer0.org1, peer0.org2)
# - Channel 'ehrchannel' must be joined
# - PATH, FABRIC_CFG_PATH, DOCKER_API_VERSION must be set

set -e

echo "============================================"
echo "  Medical Audit Chaincode Deployment"
echo "============================================"

# Configuration
CHANNEL_NAME="ehrchannel"
CC_NAME="medical-audit"
CC_VERSION="1.0"
CC_SEQUENCE=1
CC_SRC_PATH="/mnt/e/EHR/chaincode/medical-audit"
CC_LABEL="${CC_NAME}_${CC_VERSION}"

# Orderer TLS
ORDERER_TLS="/var/hyperledger/orderer/tls/ca.crt"

echo ""
echo ">>> Step 1: Vendoring Go dependencies..."
cd $CC_SRC_PATH
GO111MODULE=on go mod vendor
echo "✅ Dependencies vendored"

echo ""
echo ">>> Step 2: Packaging chaincode..."
cd /home/jeevan/fabric/fabric-samples/test-network
peer lifecycle chaincode package ${CC_NAME}.tar.gz \
    --path $CC_SRC_PATH \
    --lang golang \
    --label $CC_LABEL
echo "✅ Chaincode packaged: ${CC_NAME}.tar.gz"

echo ""
echo ">>> Step 3: Installing on Org1 peer..."
# Copy package into peer container
docker cp ${CC_NAME}.tar.gz peer0.org1.example.com:/tmp/${CC_NAME}.tar.gz
# Copy admin MSP
docker cp organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp peer0.org1.example.com:/tmp/adminmsp

docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode install /tmp/${CC_NAME}.tar.gz

echo "✅ Installed on Org1"

echo ""
echo ">>> Step 4: Installing on Org2 peer..."
docker cp ${CC_NAME}.tar.gz peer0.org2.example.com:/tmp/${CC_NAME}.tar.gz
docker cp organizations/peerOrganizations/org2.example.com/users/Admin@org2.example.com/msp peer0.org2.example.com:/tmp/adminmsp

docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org2MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:9051 \
    peer0.org2.example.com peer lifecycle chaincode install /tmp/${CC_NAME}.tar.gz

echo "✅ Installed on Org2"

echo ""
echo ">>> Step 5: Getting package ID..."
PACKAGE_ID=$(docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode queryinstalled 2>&1 | grep "${CC_LABEL}" | awk -F'Package ID: ' '{print $2}' | awk -F',' '{print $1}')

echo "Package ID: $PACKAGE_ID"

echo ""
echo ">>> Step 6: Approving for Org1..."
# Copy orderer TLS cert to peer container for orderer communication
docker cp organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/ca.crt peer0.org1.example.com:/tmp/orderer-ca.crt

docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode approveformyorg \
    -o orderer.example.com:7050 \
    --tls --cafile /tmp/orderer-ca.crt \
    --channelID $CHANNEL_NAME \
    --name $CC_NAME \
    --version $CC_VERSION \
    --sequence $CC_SEQUENCE \
    --package-id $PACKAGE_ID \
    --init-required

echo "✅ Approved for Org1"

echo ""
echo ">>> Step 7: Approving for Org2..."
docker cp organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/ca.crt peer0.org2.example.com:/tmp/orderer-ca.crt

docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org2MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:9051 \
    peer0.org2.example.com peer lifecycle chaincode approveformyorg \
    -o orderer.example.com:7050 \
    --tls --cafile /tmp/orderer-ca.crt \
    --channelID $CHANNEL_NAME \
    --name $CC_NAME \
    --version $CC_VERSION \
    --sequence $CC_SEQUENCE \
    --package-id $PACKAGE_ID \
    --init-required

echo "✅ Approved for Org2"

echo ""
echo ">>> Step 8: Checking commit readiness..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode checkcommitreadiness \
    --channelID $CHANNEL_NAME \
    --name $CC_NAME \
    --version $CC_VERSION \
    --sequence $CC_SEQUENCE \
    --init-required

echo ""
echo ">>> Step 9: Committing chaincode..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode commit \
    -o orderer.example.com:7050 \
    --tls --cafile /tmp/orderer-ca.crt \
    --channelID $CHANNEL_NAME \
    --name $CC_NAME \
    --version $CC_VERSION \
    --sequence $CC_SEQUENCE \
    --init-required \
    --peerAddresses peer0.org1.example.com:7051 \
    --tlsRootCertFiles /etc/hyperledger/fabric/tls/ca.crt \
    --peerAddresses peer0.org2.example.com:9051 \
    --tlsRootCertFiles /tmp/org2-tls-ca.crt

echo "✅ Chaincode committed"

echo ""
echo ">>> Step 10: Initializing chaincode..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode invoke \
    -o orderer.example.com:7050 \
    --tls --cafile /tmp/orderer-ca.crt \
    -C $CHANNEL_NAME \
    -n $CC_NAME \
    --isInit \
    --peerAddresses peer0.org1.example.com:7051 \
    --tlsRootCertFiles /etc/hyperledger/fabric/tls/ca.crt \
    --peerAddresses peer0.org2.example.com:9051 \
    --tlsRootCertFiles /tmp/org2-tls-ca.crt \
    -c '{"function":"InitLedger","Args":[]}'

echo "✅ Chaincode initialized"

echo ""
echo ">>> Step 11: Testing - Log a sample audit..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode invoke \
    -o orderer.example.com:7050 \
    --tls --cafile /tmp/orderer-ca.crt \
    -C $CHANNEL_NAME \
    -n $CC_NAME \
    --peerAddresses peer0.org1.example.com:7051 \
    --tlsRootCertFiles /etc/hyperledger/fabric/tls/ca.crt \
    --peerAddresses peer0.org2.example.com:9051 \
    --tlsRootCertFiles /tmp/org2-tls-ca.crt \
    -c '{"function":"LogAudit","Args":["test-record-001","CREATE","user-001","0xabcdef1234567890","{}"]}'

echo ""
echo ">>> Step 12: Testing - Query audit count..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode query \
    -C $CHANNEL_NAME \
    -n $CC_NAME \
    -c '{"function":"GetAuditCount","Args":[]}'

echo ""
echo "============================================"
echo "  ✅ DEPLOYMENT COMPLETE!"
echo "============================================"
echo ""
echo "Chaincode: $CC_NAME"
echo "Channel:   $CHANNEL_NAME"
echo "Version:   $CC_VERSION"
echo ""
