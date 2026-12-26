#!/bin/bash

# Configuration
export CORE_PEER_TLS_ENABLED=true
export CORE_PEER_LOCALMSPID=Org1MSP
export CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp
export CORE_PEER_ADDRESS=localhost:7051

echo "============================================="
echo "   MEDICAL AUDIT BLOCKCHAIN METRICS"
echo "============================================="

# 1. Fetch Blockchain Status (Height and Hashes)
echo ""
echo "🔗 FETCHING LEDGER STATUS..."
docker exec -e CORE_PEER_TLS_ENABLED=true -e CORE_PEER_LOCALMSPID=Org1MSP -e CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt -e CORE_PEER_MSPCONFIGPATH=/tmp/adminmsp -e CORE_PEER_ADDRESS=localhost:7051 peer0.org1.example.com peer channel getinfo -c ehrchannel 2>&1

echo ""
echo "============================================="
echo "   RECENT TRANSACTIONS (LIVE BLOCKS)"
echo "============================================="
echo "The following shows recent blocks permanently chained into the ledger:"
echo ""

# 2. Show recent committed blocks
docker logs peer0.org1.example.com 2>&1 | grep "Committed block" | tail -n 10

echo ""
echo "============================================="
echo "To watch NEW blocks getting created LIVE in"
echo "real-time during your presentation, run:"
echo "---------------------------------------------"
echo "docker logs -f peer0.org1.example.com | grep \"Committed block\""
echo "============================================="
