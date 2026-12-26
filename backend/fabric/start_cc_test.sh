#!/bin/bash
# Start CC container and test - run after the main deploy
set -e
export DOCKER_API_VERSION=1.44

echo ">>> Getting Package ID..."
PKGID=$(docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode queryinstalled 2>&1 \
    | grep "medical-audit_1.0" | sed 's/Package ID: //' | sed 's/, Label.*//')

echo "PKGID=$PKGID"

if [ -z "$PKGID" ]; then
    echo "ERROR: Package ID is empty!"
    exit 1
fi

echo ""
echo ">>> Starting CC container..."
docker rm -f medical-audit-cc 2>/dev/null || true
docker run -d --name medical-audit-cc --network fabric_test \
    -e CHAINCODE_SERVER_ADDRESS=0.0.0.0:9999 \
    -e "CHAINCODE_ID=$PKGID" \
    medical-audit-cc:1.0
sleep 5
echo "CC logs:"
docker logs medical-audit-cc 2>&1
echo ""

echo ">>> InitLedger..."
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
    -c '{"function":"InitLedger","Args":[]}' 2>&1
echo "✅ Init done"
sleep 3

echo ""
echo ">>> LogAudit..."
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
echo "✅ Audit logged"
sleep 3

echo ""
echo ">>> GetAuditCount..."
RESULT=$(docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode query \
    -C ehrchannel -n medical-audit \
    -c '{"function":"GetAuditCount","Args":[]}' 2>&1)
echo "Audit count: $RESULT"

echo ""
echo "============ ALL DONE ============"
