#!/bin/bash
# COMPLETE FRESH BUILD: Network + Channel + Chaincode - From scratch
set -e

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/local/go/bin:/home/jeevan/go/bin:/home/jeevan/fabric/fabric-samples/bin
export FABRIC_CFG_PATH=/home/jeevan/fabric/fabric-samples/config
export DOCKER_API_VERSION=1.44
export GOFLAGS=-buildvcs=false

cd /home/jeevan/fabric/fabric-samples/test-network

echo "============================================"
echo "  STEP 1: CLEAN TEARDOWN"
echo "============================================"
docker-compose -f compose/compose-test-net.yaml down -v 2>/dev/null || true
docker rm -f medical-audit-cc 2>/dev/null || true
docker volume prune -f 2>/dev/null || true
rm -rf organizations/peerOrganizations organizations/ordererOrganizations
rm -rf channel-artifacts system-genesis-block
mkdir -p channel-artifacts
echo "✅ Clean teardown complete"

echo ""
echo "============================================"
echo "  STEP 2: GENERATE CRYPTO"
echo "============================================"
cryptogen generate --config=./organizations/cryptogen/crypto-config-org1.yaml --output="organizations"
cryptogen generate --config=./organizations/cryptogen/crypto-config-org2.yaml --output="organizations"
cryptogen generate --config=./organizations/cryptogen/crypto-config-orderer.yaml --output="organizations"
echo "✅ Crypto generated"

echo ""
echo "============================================"
echo "  STEP 3: CREATE CHANNEL BLOCK"
echo "============================================"
configtxgen -configPath ./configtx -profile ChannelUsingRaft -outputBlock ./channel-artifacts/ehrchannel.block -channelID ehrchannel
echo "✅ Channel genesis block created"

echo ""
echo "============================================"
echo "  STEP 4: CREATE PEERCFG"
echo "============================================"
mkdir -p peercfg
cp $FABRIC_CFG_PATH/core.yaml peercfg/core.yaml
echo "✅ peercfg ready"

echo ""
echo "============================================"
echo "  STEP 5: START CONTAINERS"
echo "============================================"
docker-compose -f compose/compose-test-net.yaml up -d
sleep 15
docker ps --format 'table {{.Names}}\t{{.Status}}'
echo "✅ Containers started"

echo ""
echo "============================================"
echo "  STEP 6: COPY CERTS INTO CONTAINERS"
echo "============================================"
# Admin MSP for both peers
docker cp organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp peer0.org1.example.com:/tmp/adminmsp
docker cp organizations/peerOrganizations/org2.example.com/users/Admin@org2.example.com/msp peer0.org2.example.com:/tmp/adminmsp
# Orderer TLS CA cert for both peers
docker cp organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/ca.crt peer0.org1.example.com:/tmp/orderer-ca.crt
docker cp organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/ca.crt peer0.org2.example.com:/tmp/orderer-ca.crt
# Org2 TLS CA cert for peer0.org1 (needed for commit step)
docker cp organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt peer0.org1.example.com:/tmp/org2-tls-ca.crt
echo "✅ Certs copied"

echo ""
echo "============================================"
echo "  STEP 7: JOIN CHANNEL"
echo "============================================"
# Copy osnadmin
docker cp $(which osnadmin) orderer.example.com:/usr/local/bin/osnadmin 2>/dev/null || true

# Copy channel block to orderer
docker cp channel-artifacts/ehrchannel.block orderer.example.com:/tmp/ehrchannel.block

# Find orderer admin TLS certs
ORDERER_CA=/var/hyperledger/orderer/tls/ca.crt
ORDERER_CERT=/var/hyperledger/orderer/tls/server.crt
ORDERER_KEY=/var/hyperledger/orderer/tls/server.key

# Join orderer
docker exec orderer.example.com osnadmin channel join \
    --channelID ehrchannel \
    --config-block /tmp/ehrchannel.block \
    -o localhost:7053 \
    --ca-file $ORDERER_CA \
    --client-cert $ORDERER_CERT \
    --client-key $ORDERER_KEY
echo "✅ Orderer joined"
sleep 3

# Copy block to peers
docker cp channel-artifacts/ehrchannel.block peer0.org1.example.com:/tmp/ehrchannel.block
docker cp channel-artifacts/ehrchannel.block peer0.org2.example.com:/tmp/ehrchannel.block

# Join peer0.org1
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer channel join -b /tmp/ehrchannel.block
echo "✅ Peer0.Org1 joined"

# Join peer0.org2
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org2MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:9051 \
    peer0.org2.example.com peer channel join -b /tmp/ehrchannel.block
echo "✅ Peer0.Org2 joined"

echo ""
echo "============================================"
echo "  STEP 8: INSTALL CCAAS PACKAGE"
echo "============================================"
docker cp medical-audit-ccaas.tar.gz peer0.org1.example.com:/tmp/medical-audit-ccaas.tar.gz
docker cp medical-audit-ccaas.tar.gz peer0.org2.example.com:/tmp/medical-audit-ccaas.tar.gz

docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode install /tmp/medical-audit-ccaas.tar.gz

docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org2MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:9051 \
    peer0.org2.example.com peer lifecycle chaincode install /tmp/medical-audit-ccaas.tar.gz

echo "✅ Chaincode installed on both peers"

echo ""
echo "============================================"
echo "  STEP 9: APPROVE & COMMIT"
echo "============================================"
PKGID=$(docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer lifecycle chaincode queryinstalled 2>&1 \
    | grep "medical-audit_1.0" | sed 's/Package ID: //' | sed 's/, Label.*//')

echo "Package ID: $PKGID"

# Approve Org1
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

# Approve Org2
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

# Commit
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
echo "============================================"
echo "  STEP 10: START CC CONTAINER & TEST"
echo "============================================"
docker rm -f medical-audit-cc 2>/dev/null || true
docker run -d --name medical-audit-cc --network fabric_test \
    -e CHAINCODE_SERVER_ADDRESS=0.0.0.0:9999 \
    -e CHAINCODE_ID="$PKGID" \
    medical-audit-cc:1.0
echo "✅ CC container started"
sleep 5
docker logs medical-audit-cc 2>&1 | tail -3

# Init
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
    -c '{"function":"InitLedger","Args":[]}'

sleep 3

# LogAudit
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

sleep 3

# GetAuditCount
echo ""
echo ">>> GetAuditCount..."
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
echo "============================================"
echo "  ✅ ALL DONE - NETWORK + CHAINCODE READY"
echo "============================================"
echo "Containers:"
docker ps --format '  {{.Names}}: {{.Status}}'
echo ""
