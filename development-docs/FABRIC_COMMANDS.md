# Hyperledger Fabric - Step by Step Commands

> Run ALL commands inside **WSL Ubuntu** (open via Termius or `wsl -d Ubuntu`)

---

## Step 1: Open WSL and Become Root

```bash
# If using Termius: connect to WSL
# If using terminal: 
wsl -d Ubuntu

# Switch to root (avoids sudo password issues)
sudo su
```

## Step 2: Start Docker

```bash
# Fix iptables for WSL2 (run once)
update-alternatives --set iptables /usr/sbin/iptables-legacy
update-alternatives --set ip6tables /usr/sbin/ip6tables-legacy

# Start Docker
service docker start

# Verify Docker works
docker run --rm hello-world
```

## Step 3: Set Environment Variables

```bash
# Run this EVERY time you open a new terminal
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/jeevan/fabric/fabric-samples/bin
export FABRIC_CFG_PATH=/home/jeevan/fabric/fabric-samples/config
export DOCKER_API_VERSION=1.44
```

## Step 4: Clean Any Previous Network

```bash
cd /home/jeevan/fabric/fabric-samples/test-network

# Stop and remove everything
docker rm -f $(docker ps -aq) 2>/dev/null
docker volume prune -f 2>/dev/null
docker network rm fabric_test 2>/dev/null

# Clean old crypto and artifacts
rm -rf organizations/peerOrganizations organizations/ordererOrganizations
rm -rf channel-artifacts system-genesis-block
mkdir -p channel-artifacts
```

## Step 5: Generate Crypto Material

```bash
cd /home/jeevan/fabric/fabric-samples/test-network

# Generate certificates for Org1, Org2, and Orderer
cryptogen generate --config=./organizations/cryptogen/crypto-config-org1.yaml --output="organizations"
cryptogen generate --config=./organizations/cryptogen/crypto-config-org2.yaml --output="organizations"
cryptogen generate --config=./organizations/cryptogen/crypto-config-orderer.yaml --output="organizations"

# Generate connection profiles
./organizations/ccp-generate.sh
```

## Step 6: Create Genesis Block

```bash
cd /home/jeevan/fabric/fabric-samples/test-network

configtxgen -profile ChannelUsingRaft -outputBlock ./channel-artifacts/ehrchannel.block -channelID ehrchannel --configPath ./configtx
```

## Step 7: Start Docker Containers

```bash
cd /home/jeevan/fabric/fabric-samples/test-network

docker-compose -f compose/compose-test-net.yaml up -d

# Wait 15 seconds for containers to fully start
sleep 15

# Verify all 3 containers are running
docker ps --format 'table {{.Names}}\t{{.Status}}'
```

**You should see:**
```
NAMES                     STATUS
peer0.org1.example.com    Up X seconds
peer0.org2.example.com    Up X seconds
orderer.example.com       Up X seconds
```

## Step 8: Join Orderer to Channel

```bash
# Copy genesis block into orderer container
docker cp ./channel-artifacts/ehrchannel.block orderer.example.com:/tmp/ehrchannel.block

# Join orderer to channel
docker exec orderer.example.com osnadmin channel join \
    --channelID ehrchannel \
    --config-block /tmp/ehrchannel.block \
    -o localhost:7053 \
    --ca-file /etc/hyperledger/fabric/tls/ca.crt \
    --client-cert /etc/hyperledger/fabric/tls/server.crt \
    --client-key /etc/hyperledger/fabric/tls/server.key
```

**Expected output:** `Status: 201` (channel joined)

## Step 9: Join Org1 Peer to Channel

```bash
# Copy block to peer1
docker cp ./channel-artifacts/ehrchannel.block peer0.org1.example.com:/tmp/ehrchannel.block

# Join peer
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer channel join -b /tmp/ehrchannel.block
```

**Expected output:** `Successfully submitted proposal to join channel`

## Step 10: Join Org2 Peer to Channel

```bash
# Copy block to peer2
docker cp ./channel-artifacts/ehrchannel.block peer0.org2.example.com:/tmp/ehrchannel.block

# Join peer
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org2MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:9051 \
    peer0.org2.example.com peer channel join -b /tmp/ehrchannel.block
```

**Expected output:** `Successfully submitted proposal to join channel`

## Step 11: Verify Channel

```bash
# Check channels on Org1
docker exec \
    -e CORE_PEER_TLS_ENABLED=true \
    -e CORE_PEER_LOCALMSPID=Org1MSP \
    -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt \
    -e CORE_PEER_MSPCONFIGPATH=/etc/hyperledger/fabric/msp \
    -e CORE_PEER_ADDRESS=localhost:7051 \
    peer0.org1.example.com peer channel list
```

**Expected output:** Should show `ehrchannel`

---

## 🎉 NETWORK IS READY!

If you see `ehrchannel` in the channel list, the network is fully running.

**Next steps will be:**
1. Deploy chaincode (smart contract)
2. Connect the EHR backend to Fabric

---

## Quick Restart (if WSL/Docker stopped)

```bash
sudo su
service docker start
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/jeevan/fabric/fabric-samples/bin
export FABRIC_CFG_PATH=/home/jeevan/fabric/fabric-samples/config
export DOCKER_API_VERSION=1.44

# Start existing containers
docker start peer0.org1.example.com peer0.org2.example.com orderer.example.com
```
