#!/bin/bash
# Hyperledger Fabric Setup Script
set -e

echo "=== Step 1: Installing Go 1.21 ==="
cd /tmp
if [ ! -f "go1.21.5.linux-amd64.tar.gz" ]; then
  curl -sLO https://go.dev/dl/go1.21.5.linux-amd64.tar.gz
fi
rm -rf /usr/local/go
tar -C /usr/local -xzf go1.21.5.linux-amd64.tar.gz

# Add Go to PATH for jeevan user
grep -q '/usr/local/go/bin' /home/jeevan/.bashrc || echo 'export PATH=$PATH:/usr/local/go/bin' >> /home/jeevan/.bashrc
grep -q 'GOPATH' /home/jeevan/.bashrc || echo 'export GOPATH=$HOME/go' >> /home/jeevan/.bashrc

echo "Go version: $(/usr/local/go/bin/go version)"

echo "=== Step 2: Installing Node.js 18 ==="
if ! command -v node &> /dev/null; then
  curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
  apt-get install -y nodejs
fi
echo "Node version: $(node --version)"
echo "NPM version: $(npm --version)"

echo "=== Step 3: Docker check ==="
service docker start || true
echo "Docker version: $(docker --version)"
echo "Docker Compose version: $(docker-compose --version)"

echo ""
echo "=== ALL PREREQUISITES INSTALLED ==="
echo ""
