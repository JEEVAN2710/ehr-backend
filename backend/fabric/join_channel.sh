#!/bin/bash
set -e
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/jeevan/fabric/fabric-samples/bin
export FABRIC_CFG_PATH=/home/jeevan/fabric/fabric-samples/config
export DOCKER_API_VERSION=1.44

NETWORK_DIR=/home/jeevan/fabric/fabric-samples/test-network

# Step 1: Make sure containers are running
echo "=== Checking containers ==="
docker ps --format '{{.Names}} {{.Status}}'

# Step 2: Check if ports are reachable
echo ""
echo "=== Port check ==="
nc -zv 127.0.0.1 7051 2>&1 || {
    echo "Port 7051 not reachable on localhost, docker restart needed"
    service docker restart
    sleep 5
    docker start peer0.org1.example.com peer0.org2.example.com orderer.example.com 2>/dev/null || true
    sleep 10
    nc -zv 127.0.0.1 7051 2>&1 || echo "STILL NOT REACHABLE"
}

# Step 3: Fetch the channel genesis block from orderer
echo ""
echo "=== Fetching channel genesis block ==="

# Set env for Org1
export CORE_PEER_TLS_ENABLED=true
export CORE_PEER_LOCALMSPID="Org1MSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${NETWORK_DIR}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${NETWORK_DIR}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp
export CORE_PEER_ADDRESS=localhost:7051

# Check if channel block already exists
if [ -f "${NETWORK_DIR}/channel-artifacts/ehrchannel.block" ]; then
    echo "Channel block already exists"
else
    echo "Fetching channel block from orderer..."
    peer channel fetch 0 ${NETWORK_DIR}/channel-artifacts/ehrchannel.block \
        -o localhost:7050 \
        --ordererTLSHostnameOverride orderer.example.com \
        -c ehrchannel \
        --tls \
        --cafile ${NETWORK_DIR}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem 2>&1
fi

# Step 4: Join Org1 peer to channel
echo ""
echo "=== Joining Org1 peer to channel ==="
peer channel join -b ${NETWORK_DIR}/channel-artifacts/ehrchannel.block 2>&1

# Step 5: Join Org2 peer to channel
echo ""
echo "=== Joining Org2 peer to channel ==="
export CORE_PEER_LOCALMSPID="Org2MSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${NETWORK_DIR}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${NETWORK_DIR}/organizations/peerOrganizations/org2.example.com/users/Admin@org2.example.com/msp
export CORE_PEER_ADDRESS=localhost:9051

peer channel join -b ${NETWORK_DIR}/channel-artifacts/ehrchannel.block 2>&1

# Step 6: Set anchor peers for Org1
echo ""
echo "=== Setting anchor peers for Org1 ==="
export CORE_PEER_LOCALMSPID="Org1MSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${NETWORK_DIR}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${NETWORK_DIR}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp
export CORE_PEER_ADDRESS=localhost:7051

peer channel update -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com -c ehrchannel \
    -f ${NETWORK_DIR}/channel-artifacts/Org1MSPanchors.tx \
    --tls --cafile ${NETWORK_DIR}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem 2>&1 || echo "Anchor peer update skipped (may not be critical)"

echo ""
echo "=== CHANNEL SETUP COMPLETE ==="
echo "Channel 'ehrchannel' created and peers joined!"
