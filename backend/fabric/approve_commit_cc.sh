#!/bin/bash
# CCaaS Chaincode Approval and Commit Script
# Run this in WSL from: /home/jeevan/fabric/fabric-samples/test-network

set -e

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/local/go/bin:/home/jeevan/go/bin:/home/jeevan/fabric/fabric-samples/bin
export FABRIC_CFG_PATH=/home/jeevan/fabric/fabric-samples/config
export DOCKER_API_VERSION=1.44

CHANNEL_NAME="ehrchannel"
CC_NAME="medical-audit"
CC_VERSION="1.0"
CC_SEQUENCE=1

echo ">>> Getting Package ID..."
PACKAGE_ID=$(docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode queryinstalled 2>&1 | grep "${CC_NAME}_${CC_VERSION}" | sed 's/Package ID: //' | sed 's/, Label.*//')

echo "Package ID: $PACKAGE_ID"

echo ""
echo ">>> Approving for Org1..."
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
    --package-id "$PACKAGE_ID"

echo "✅ Org1 approved"

echo ""
echo ">>> Approving for Org2..."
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
    --package-id "$PACKAGE_ID"

echo "✅ Org2 approved"

echo ""
echo ">>> Checking commit readiness..."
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
    --sequence $CC_SEQUENCE

echo ""
echo ">>> Committing chaincode..."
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
    --peerAddresses peer0.org1.example.com:7051 \
    --tlsRootCertFiles /etc/hyperledger/fabric/tls/ca.crt \
    --peerAddresses peer0.org2.example.com:9051 \
    --tlsRootCertFiles /tmp/org2-tls-ca.crt

echo "✅ Chaincode committed"

echo ""
echo ">>> Starting chaincode container..."
docker run -d \
    --name medical-audit-cc \
    --network fabric_test \
    -e CHAINCODE_SERVER_ADDRESS=0.0.0.0:9999 \
    -e CHAINCODE_ID="$PACKAGE_ID" \
    medical-audit-cc:1.0

echo "✅ Chaincode container started"

echo ""
echo ">>> Waiting 5 seconds for chaincode to start..."
sleep 5

echo ""
echo ">>> Testing: InitLedger..."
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
    -c '{"function":"InitLedger","Args":[]}'

echo ""
echo ">>> Testing: LogAudit..."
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
    -c '{"function":"LogAudit","Args":["test-record-001","CREATE","user-001","0xabcdef1234567890","{}"]}'

echo ""
echo ">>> Testing: GetAuditCount..."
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
