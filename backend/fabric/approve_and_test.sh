#!/bin/bash
set -e
export DOCKER_API_VERSION=1.44

cd /home/jeevan/fabric/fabric-samples/test-network

echo ">>> Getting Package ID..."
PKGID=$(docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode queryinstalled 2>&1 \
    | grep "medical-audit_1.0" \
    | sed 's/Package ID: //' \
    | sed 's/, Label.*//')

echo "Package ID: $PKGID"

echo ""
echo ">>> Approve Org1..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode approveformyorg \
    -o orderer.example.com:7050 --tls --cafile /tmp/orderer-ca.crt \
    --channelID ehrchannel --name medical-audit --version 1.0 --sequence 1 \
    --package-id "$PKGID"
echo "✅ Org1 approved"

echo ""
echo ">>> Approve Org2..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org2MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:9051 \
    peer0.org2.example.com peer lifecycle chaincode approveformyorg \
    -o orderer.example.com:7050 --tls --cafile /tmp/orderer-ca.crt \
    --channelID ehrchannel --name medical-audit --version 1.0 --sequence 1 \
    --package-id "$PKGID"
echo "✅ Org2 approved"

echo ""
echo ">>> Commit..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode commit \
    -o orderer.example.com:7050 --tls --cafile /tmp/orderer-ca.crt \
    --channelID ehrchannel --name medical-audit --version 1.0 --sequence 1 \
    --peerAddresses peer0.org1.example.com:7051 \
    --tlsRootCertFiles /etc/hyperledger/fabric/tls/ca.crt \
    --peerAddresses peer0.org2.example.com:9051 \
    --tlsRootCertFiles /tmp/org2-tls-ca.crt
echo "✅ Committed"

echo ""
echo ">>> Start chaincode container..."
docker rm -f medical-audit-cc 2>/dev/null || true
docker run -d --name medical-audit-cc --network fabric_test \
    -e CHAINCODE_SERVER_ADDRESS=0.0.0.0:9999 \
    -e CHAINCODE_ID="$PKGID" \
    medical-audit-cc:1.0
echo "✅ CC container started"
sleep 5
docker logs medical-audit-cc 2>&1 | tail -3

echo ""
echo ">>> Init..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode invoke \
    -o orderer.example.com:7050 --tls --cafile /tmp/orderer-ca.crt \
    -C ehrchannel -n medical-audit \
    --peerAddresses peer0.org1.example.com:7051 \
    --tlsRootCertFiles /etc/hyperledger/fabric/tls/ca.crt \
    -c '{"function":"InitLedger","Args":[]}'
echo "✅ Init done"

sleep 3

echo ""
echo ">>> Test LogAudit..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode invoke \
    -o orderer.example.com:7050 --tls --cafile /tmp/orderer-ca.crt \
    -C ehrchannel -n medical-audit \
    --peerAddresses peer0.org1.example.com:7051 \
    --tlsRootCertFiles /etc/hyperledger/fabric/tls/ca.crt \
    -c '{"function":"LogAudit","Args":["test-001","CREATE","user-001","0xabcdef","{}"]}' 2>&1

sleep 3

echo ""
echo ">>> Test GetAuditCount..."
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode query \
    -C ehrchannel -n medical-audit \
    -c '{"function":"GetAuditCount","Args":[]}'

echo ""
echo "============ ALL DONE ============"
