# 🚀 TiTan Private Chain

Một private blockchain hoàn chỉnh được xây dựng trên **Substrate Framework** với cơ chế **Proof of Stake (PoS)** tương tự Ethereum, tích hợp **Blockscout Explorer** và **Docker deployment**.

## ✨ Features

- ✅ **Proof of Stake Consensus** (Aura + Grandpa)
- ✅ **TITAN Token** - Native cryptocurrency
- ✅ **Blockscout Explorer** - Blockchain explorer
- ✅ **Docker Deployment** - Easy setup and management
- ✅ **React Frontend** - Modern web interface
- ✅ **Multi-validator Support** - Scalable network
- ✅ **Smart Contract Ready** - ink! support
- ✅ **Monitoring & Metrics** - Prometheus integration

## 🏗️ Architecture

### Core Components
- **Consensus**: Aura + Grandpa (PoS)
- **Runtime**: Custom Rust runtime
- **Frontend**: React + Polkadot.js
- **Explorer**: Blockscout
- **Backend**: Substrate node
- **Database**: PostgreSQL + Redis
- **Proxy**: Nginx

### Network Configuration
- **Block Time**: 6 seconds
- **Era Duration**: 24 hours
- **Minimum Stake**: 1,000 TITAN
- **Validator Count**: 4-16 validators
- **Token**: TITAN (Titan Token)
- **Chain ID**: 42

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Compose
- Rust 1.70+ (for local development)
- Node.js 18+ (for frontend)

### 1. Clone Repository
```bash
git clone <repository-url>
cd TiTan-PrivateChain
```

### 2. Deploy with Docker (Recommended)
```bash
# Deploy entire stack
./scripts/manage.sh deploy

# Or use deploy script directly
./scripts/deploy.sh
```

### 3. Access Services
- **🌐 Blockscout Explorer**: http://localhost
- **🔗 RPC Endpoint**: http://localhost/rpc/
- **📊 Prometheus Metrics**: http://localhost:9615
- **⚡ React Frontend**: http://localhost:3000

## 🔧 Management Commands

```bash
# Show all available commands
./scripts/manage.sh help

# Start services
./scripts/manage.sh start

# Stop services
./scripts/manage.sh stop

# Check status
./scripts/manage.sh status

# View logs
./scripts/manage.sh logs
./scripts/manage.sh logs blockscout

# Restart services
./scripts/manage.sh restart

# Generate keys
./scripts/manage.sh keys

# Clean up everything
./scripts/manage.sh cleanup
```

## 🔑 Key Information

### Private Key
```
8bdbcf66b92bf66d910d535124badfe77660ea116c2bd40c75e104c6609d4245
```

### Token Details
- **Symbol**: TITAN
- **Name**: Titan Token
- **Decimals**: 12
- **Total Supply**: 1,000,000,000 TITAN
- **Inflation**: 5% annually

### Pre-funded Accounts
- Alice: 1,000,000,000 TITAN
- Bob: 1,000,000,000 TITAN
- Charlie: 1,000,000,000 TITAN
- Dave: 1,000,000,000 TITAN

## 🐳 Docker Services

| Service | Port | Description |
|---------|------|-------------|
| TiTan Node | 9944 | Blockchain node (RPC/WS) |
| TiTan Node | 30333 | P2P networking |
| TiTan Node | 9615 | Prometheus metrics |
| Blockscout | 4000 | Blockchain explorer |
| PostgreSQL | 5432 | Database |
| Redis | 6379 | Cache |
| Nginx | 80 | Reverse proxy |

## 📁 Project Structure

```
TiTan-PrivateChain/
├── src/                    # Rust source code
│   ├── runtime/           # Blockchain runtime
│   ├── node/              # Node implementation
│   └── main.rs            # Entry point
├── frontend/              # React frontend
├── scripts/               # Management scripts
├── nginx/                 # Nginx configuration
├── chains/                # Chain specifications
├── docker-compose.yml     # Docker services
├── Dockerfile             # Node container
├── blockscout-config.env  # Explorer configuration
└── README.md              # This file
```

## 🔧 Configuration

### Environment Variables
Key configuration is in `.env` file:
```bash
PRIVATE_KEY=8bdbcf66b92bf66d910d535124badfe77660ea116c2bd40c75e104c6609d4245
NETWORK_NAME=TiTan
TOKEN_SYMBOL=TITAN
CHAIN_ID=42
```

### Blockscout Configuration
Blockscout is configured via `blockscout-config.env`:
```bash
NETWORK=TiTan
COIN=TITAN
COIN_NAME=Titan Token
ETHEREUM_JSONRPC_VARIANT=substrate
```

## 🌐 Network Modes

### Development Mode
Single validator for testing:
```bash
./scripts/start-dev.sh
```

### Local Testnet Mode
Multi-validator network:
```bash
./scripts/start-local.sh
```

### Production Mode
Full deployment with Docker:
```bash
./scripts/manage.sh deploy
```

## 🔒 Security

### Validator Security
- Use dedicated servers
- Keep private keys secure
- Monitor performance
- Regular updates

### Network Security
- Firewall configuration
- DDoS protection
- SSL certificates
- Access control

## 📊 Monitoring

### Prometheus Metrics
- Node performance
- Network statistics
- Validator metrics
- Custom dashboards

### Health Checks
- Service status monitoring
- Automatic restarts
- Error logging
- Performance alerts

## 🛠️ Development

### Adding Custom Pallets
1. Create pallet in `src/pallets/`
2. Add to runtime in `src/runtime/lib.rs`
3. Update `Cargo.toml`
4. Rebuild: `cargo build --release`

### Smart Contracts
```bash
# Install cargo-contract
cargo install cargo-contract --force

# Create new contract
cargo contract new my-contract
cd my-contract
cargo contract build
```

### Testing
```bash
# Unit tests
cargo test

# Integration tests
cargo test --test integration_tests

# Benchmarks
cargo run --release --bin titan-node -- benchmark
```

## 📚 Documentation

- [Setup Guide](docs/SETUP.md) - Detailed setup instructions
- [API Documentation](docs/API.md) - RPC API reference
- [Development Guide](docs/DEVELOPMENT.md) - Development workflow

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## 📄 License

MIT License - see LICENSE file for details.

## 🆘 Support

- **GitHub Issues**: [Repository Issues]
- **Documentation**: [Project Wiki]
- **Community**: [Discord/Telegram]

---

**TiTan Private Chain** - Built with ❤️ using Substrate Framework

## 🏗️ Kiến trúc

### Core Components
- **Consensus**: Aura + Grandpa (PoS)
- **Runtime**: Custom Rust runtime
- **Frontend**: React + Polkadot.js
- **Backend**: Substrate node
- **Database**: RocksDB

### Features
- ✅ Proof of Stake consensus
- ✅ Smart contract support (ink!)
- ✅ Web3 compatibility
- ✅ Custom tokenomics
- ✅ Validator staking
- ✅ Governance module
- ✅ Cross-chain bridge ready

## 🚀 Quick Start

### Prerequisites
- Rust 1.70+
- Node.js 18+
- Git

### Installation
```bash
# Clone repository
git clone <repository-url>
cd TiTan-PrivateChain

# Install Rust dependencies
cargo build --release

# Install frontend dependencies
cd frontend
npm install
```

### Running the Network
```bash
# Start validator node
./target/release/titan-node --validator --name "Validator-1"

# Start frontend
cd frontend
npm start
```

## 📁 Project Structure
```
TiTan-PrivateChain/
├── runtime/           # Custom runtime logic
├── node/             # Substrate node implementation
├── pallets/          # Custom pallets
├── frontend/         # React frontend
├── scripts/          # Deployment scripts
└── docs/             # Documentation
```

## 🔧 Configuration

### Network Parameters
- **Block Time**: 6 seconds
- **Era Duration**: 24 hours
- **Minimum Stake**: 1000 TITAN
- **Validator Count**: 4-16 validators

### Tokenomics
- **Total Supply**: 1,000,000,000 TITAN
- **Inflation Rate**: 5% annually
- **Staking Rewards**: 8-12% APY

## 📚 Documentation

Chi tiết kỹ thuật và API documentation có thể tìm thấy trong thư mục `docs/`.

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## 📄 License

MIT License - see LICENSE file for details.
