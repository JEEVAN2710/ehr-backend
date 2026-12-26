#!/bin/bash
export DOCKER_API_VERSION=1.44

echo "=== Containers ==="
docker ps --format 'table {{.Names}}\t{{.Status}}'

echo ""
echo "=== GetAuditCount ==="
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode query \
    -C ehrchannel -n medical-audit \
    -c '{"function":"GetAuditCount","Args":[]}' 2>&1

echo ""
echo "=== GetRecordAudits for test-001 ==="
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode query \
    -C ehrchannel -n medical-audit \
    -c '{"function":"GetRecordAudits","Args":["test-001"]}' 2>&1

echo ""
echo "=== VerifyIntegrity ==="
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer chaincode query \
    -C ehrchannel -n medical-audit \
    -c '{"function":"VerifyIntegrity","Args":["test-001","0xabcdef"]}' 2>&1

echo ""
echo "=== CC Container Logs ==="
docker logs medical-audit-cc 2>&1 | tail -5

echo ""
echo "VERIFICATION COMPLETE"
