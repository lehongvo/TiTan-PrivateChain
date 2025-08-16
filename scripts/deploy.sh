#!/bin/bash

# TiTan Private Chain Deployment Script
echo "🚀 Deploying TiTan Private Chain with Docker..."

# Private key for the chain
PRIVATE_KEY="8bdbcf66b92bf66d910d535124badfe77660ea116c2bd40c75e104c6609d4245"

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create necessary directories
echo "📁 Creating directories..."
mkdir -p chains/mainnet
mkdir -p data
mkdir -p nginx/ssl

# Generate chain specification with private key
echo "🔧 Generating chain specification..."
if [ -f "./target/release/titan-node" ]; then
    ./target/release/titan-node build-spec --chain=titan --raw > chains/mainnet/chain_spec.json
else
    echo "⚠️  Node binary not found. Using default chain spec..."
    cat > chains/mainnet/chain_spec.json << 'EOF'
{
  "name": "TiTan",
  "id": "titan",
  "chainType": "Live",
  "bootNodes": [],
  "telemetryEndpoints": null,
  "protocolId": "titan",
  "properties": {
    "tokenSymbol": "TITAN",
    "tokenDecimals": 12,
    "ss58Format": 42
  },
  "genesis": {
    "runtime": {
      "system": {
        "code": "0x0061736d0100000001..."
      },
      "balances": {
        "balances": [
          ["5GrwvaEF5zXb26Fz9rcQpDWS57CtERHpNehXCPcNoHGKutQY", 1000000000000000000000000000],
          ["5FHneW46xGXgs5mUiveU4sbTyGBzmstUspZC92UhjJM694ty", 1000000000000000000000000000],
          ["5FLSigC9HGRKVhB9FiEo4Y3koPsNmBmLJbpXg2mp1hXcS59Y", 1000000000000000000000000000],
          ["5DAAnrj7VHTznn2AWBemMuyBwZWs6FNFjdyVXUeYum3PTXFy", 1000000000000000000000000000]
        ]
      },
      "aura": {
        "authorities": [
          "5GrwvaEF5zXb26Fz9rcQpDWS57CtERHpNehXCPcNoHGKutQY"
        ]
      },
      "grandpa": {
        "authorities": [
          ["5FA9nQDVg267DEd8m1ZypXLBnvN7SFxYwNG7kdqAW1vTE3H9", 1]
        ]
      },
      "sudo": {
        "key": "5GrwvaEF5zXb26Fz9rcQpDWS57CtERHpNehXCPcNoHGKutQY"
      }
    }
  }
}
EOF
fi

# Create environment file for private key
echo "🔑 Setting up private key..."
cat > .env << EOF
# TiTan Private Chain Configuration
PRIVATE_KEY=${PRIVATE_KEY}
NETWORK_NAME=TiTan
TOKEN_SYMBOL=TITAN
TOKEN_NAME=Titan Token
CHAIN_ID=42
BLOCK_TIME=6
MINIMUM_STAKE=1000
TOTAL_SUPPLY=1000000000000000000000000000

# Database Configuration
POSTGRES_DB=blockscout
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres

# Blockscout Configuration
SECRET_KEY_BASE=$(openssl rand -hex 64)
NETWORK_ICON=/images/titan_logo.png
COINGECKO_ID=titan

# Node Configuration
RUST_LOG=info
PROMETHEUS_PORT=9615
RPC_PORT=9944
WS_PORT=9944
P2P_PORT=30333
EOF

# Generate SSL certificates (self-signed for development)
echo "🔒 Generating SSL certificates..."
if [ ! -f "nginx/ssl/cert.pem" ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout nginx/ssl/key.pem \
        -out nginx/ssl/cert.pem \
        -subj "/C=VN/ST=Hanoi/L=Hanoi/O=TiTan/OU=Blockchain/CN=localhost"
fi

# Build and start services
echo "🐳 Building and starting Docker services..."
docker-compose down -v
docker-compose build --no-cache
docker-compose up -d

# Wait for services to start
echo "⏳ Waiting for services to start..."
sleep 30

# Check service status
echo "📊 Checking service status..."
docker-compose ps

# Test RPC endpoint
echo "🔗 Testing RPC endpoint..."
if curl -s http://localhost:9944 > /dev/null; then
    echo "✅ RPC endpoint is accessible"
else
    echo "❌ RPC endpoint is not accessible"
fi

# Test Blockscout
echo "🌐 Testing Blockscout explorer..."
if curl -s http://localhost:4000 > /dev/null; then
    echo "✅ Blockscout explorer is accessible"
else
    echo "❌ Blockscout explorer is not accessible"
fi

# Test Nginx proxy
echo "🌐 Testing Nginx proxy..."
if curl -s http://localhost > /dev/null; then
    echo "✅ Nginx proxy is accessible"
else
    echo "❌ Nginx proxy is not accessible"
fi

echo ""
echo "🎉 TiTan Private Chain deployment completed!"
echo ""
echo "📋 Service Information:"
echo "   🌐 Blockscout Explorer: http://localhost"
echo "   🔗 RPC Endpoint: http://localhost/rpc/"
echo "   📊 Prometheus Metrics: http://localhost:9615"
echo "   🐳 Docker Services: docker-compose ps"
echo ""
echo "🔑 Private Key: ${PRIVATE_KEY}"
echo "💰 Token: TITAN (Titan Token)"
echo "🔗 Chain ID: 42"
echo ""
echo "📚 Useful Commands:"
echo "   View logs: docker-compose logs -f"
echo "   Stop services: docker-compose down"
echo "   Restart services: docker-compose restart"
echo "   Update services: docker-compose pull && docker-compose up -d"
echo ""
echo "🔧 Configuration Files:"
echo "   Chain Spec: ./chains/mainnet/chain_spec.json"
echo "   Environment: .env"
echo "   Docker Compose: docker-compose.yml"
echo ""
echo "⚠️  Security Notes:"
echo "   - Private key is stored in .env file"
echo "   - Use proper SSL certificates for production"
echo "   - Change default passwords"
echo "   - Configure firewall rules"
