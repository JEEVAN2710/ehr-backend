#!/bin/bash
set -e
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/jeevan/fabric/fabric-samples/bin
export FABRIC_CFG_PATH=/home/jeevan/fabric/fabric-samples/config
export DOCKER_API_VERSION=1.44

# Fix Docker daemon config for iptables
cat > /etc/docker/daemon.json << 'EOF'
{
  "iptables": true
}
EOF

# Restart Docker
service docker stop
sleep 2
service docker start
sleep 5

echo "=== Docker restarted ==="

# Clean any existing network
cd /home/jeevan/fabric/fabric-samples/test-network
./network.sh down 2>&1 || true
sleep 3

# Generate crypto material and start network
./network.sh up 2>&1
sleep 5

echo "=== Network up ==="
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'

# Wait and check ports
sleep 15
echo "=== Port check ==="
nc -zv 127.0.0.1 7051 2>&1 || echo "PORT 7051 NOT REACHABLE"
nc -zv 127.0.0.1 7050 2>&1 || echo "PORT 7050 NOT REACHABLE"
nc -zv 127.0.0.1 9051 2>&1 || echo "PORT 9051 NOT REACHABLE"

# Get container IP and try direct connection
PEER_IP=$(docker inspect peer0.org1.example.com --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}')
echo "Peer0.Org1 IP: $PEER_IP"
nc -zv $PEER_IP 7051 2>&1 || echo "DIRECT IP ALSO FAILED"

echo "=== Script done ==="
