#!/bin/bash
# Fabric network setup using docker exec to bypass WSL2 port forwarding issues
set -e
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/jeevan/fabric/fabric-samples/bin
export FABRIC_CFG_PATH=/home/jeevan/fabric/fabric-samples/config
export DOCKER_API_VERSION=1.44
NETWORK_DIR=/home/jeevan/fabric/fabric-samples/test-network

echo "========================================="
echo "STEP 1: CHECK / START CONTAINERS"
echo "========================================="
cd $NETWORK_DIR

# Check if containers exist and start them
if docker ps -a --format '{{.Names}}' | grep -q peer0.org1; then
    echo "Containers exist, starting them..."
    docker start peer0.org1.example.com peer0.org2.example.com orderer.example.com 2>/dev/null || true
else
    echo "No containers found, generating crypto and starting..."
    
    # Generate crypto if needed
    if [ ! -d "organizations/peerOrganizations" ]; then
        cryptogen generate --config=./organizations/cryptogen/crypto-config-org1.yaml --output="organizations"
        cryptogen generate --config=./organizations/cryptogen/crypto-config-org2.yaml --output="organizations"
        cryptogen generate --config=./organizations/cryptogen/crypto-config-orderer.yaml --output="organizations"
        ./organizations/ccp-generate.sh
    fi
    
    # Generate genesis block if needed
    mkdir -p channel-artifacts
    if [ ! -f "channel-artifacts/ehrchannel.block" ]; then
        configtxgen -profile ChannelUsingRaft -outputBlock ./channel-artifacts/ehrchannel.block -channelID ehrchannel --configPath ./configtx
    fi
    
    # Start containers
    docker-compose -f compose/compose-test-net.yaml up -d
fi

sleep 10
docker ps --format 'table {{.Names}}\t{{.Status}}'

echo ""
echo "========================================="
echo "STEP 2: JOIN ORDERER TO CHANNEL (via docker exec)"
echo "========================================="
# Copy genesis block into orderer container
docker cp ./channel-artifacts/ehrchannel.block orderer.example.com:/tmp/ehrchannel.block

# Join orderer using osnadmin inside the container
docker exec orderer.example.com osnadmin channel join \
    --channelID ehrchannel \
    --config-block /tmp/ehrchannel.block \
    -o localhost:7053 \
    --ca-file /etc/hyperledger/fabric/tls/ca.crt \
    --client-cert /etc/hyperledger/fabric/tls/server.crt \
    --client-key /etc/hyperledger/fabric/tls/server.key 2>&1 || echo "Orderer may already be joined"

sleep 3

echo ""
echo "========================================="  
echo "STEP 3: JOIN ORG1 PEER (via docker exec)"
echo "========================================="
# Copy genesis block into peer1 container
docker cp ./channel-artifacts/ehrchannel.block peer0.org1.example.com:/tmp/ehrchannel.block

# Join peer using docker exec - the peer talks to itself via localhost inside the container
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer channel join -b /tmp/ehrchannel.block 2>&1

echo "Org1 peer joined!"

echo ""
echo "========================================="
echo "STEP 4: JOIN ORG2 PEER (via docker exec)"
echo "========================================="
# Copy genesis block into peer2 container
docker cp ./channel-artifacts/ehrchannel.block peer0.org2.example.com:/tmp/ehrchannel.block

docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org2MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:9051 \
    peer0.org2.example.com peer channel join -b /tmp/ehrchannel.block 2>&1

echo "Org2 peer joined!"

echo ""
echo "========================================="
echo "STEP 5: VERIFY"
echo "========================================="
# List channels on Org1 peer
echo "Channels on Org1:"
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer channel list 2>&1

echo ""
echo "Channels on Org2:"
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org2MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:9051 \
    peer0.org2.example.com peer channel list 2>&1

echo ""
echo "========================================="
echo "FABRIC NETWORK READY!"
echo "========================================="
echo "Channel: ehrchannel"
echo "Containers running:"
docker ps --format 'table {{.Names}}\t{{.Status}}'
