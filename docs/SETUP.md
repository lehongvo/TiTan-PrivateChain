# TiTan Private Chain - Setup Guide

## 🚀 Quick Start

### Prerequisites

1. **Rust** (1.70+)
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   source ~/.cargo/env
   rustup update
   ```

2. **Node.js** (18+)
   ```bash
   # macOS
   brew install node
   
   # Ubuntu/Debian
   curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
   sudo apt-get install -y nodejs
   ```

3. **Git**
   ```bash
   # macOS
   brew install git
   
   # Ubuntu/Debian
   sudo apt-get install git
   ```

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd TiTan-PrivateChain
   ```

2. **Build the project**
   ```bash
   ./build.sh
   ```

3. **Start development node**
   ```bash
   ./scripts/start-dev.sh
   ```

4. **Start frontend** (in new terminal)
   ```bash
   cd frontend
   npm install
   npm start
   ```

## 🔧 Configuration

### Network Parameters

- **Block Time**: 6 seconds
- **Era Duration**: 24 hours (14400 blocks)
- **Minimum Stake**: 1000 TITAN
- **Validator Count**: 4-16 validators
- **Sessions Per Era**: 6
- **Bonding Duration**: 672 eras (28 days)

### Tokenomics

- **Total Supply**: 1,000,000,000 TITAN
- **Decimals**: 12
- **Inflation Rate**: 5% annually
- **Staking Rewards**: 8-12% APY
- **Existential Deposit**: 500 TITAN

### Genesis Configuration

The genesis configuration includes:

- **Pre-funded accounts**: Alice, Bob, Charlie, Dave
- **Initial balance**: 1,000,000,000 TITAN each
- **Validator setup**: All accounts are validators
- **Sudo account**: Alice has admin rights

## 🌐 Network Modes

### Development Mode
Single validator for development and testing:
```bash
./scripts/start-dev.sh
```

### Local Testnet Mode
Multi-validator network for testing:
```bash
./scripts/start-local.sh
```

### Production Mode
Full network with custom configuration:
```bash
./target/release/titan-node \
  --base-path ./data/production \
  --chain ./chains/mainnet/chain_spec.json \
  --validator \
  --name "TiTan-Production-Node" \
  --rpc-external \
  --ws-external \
  --port 30333 \
  --rpc-port 9944
```

## 🔑 Key Management

### Generate Account Keys
```bash
# Generate new account
./target/release/titan-node key generate --scheme sr25519

# Generate with password
./target/release/titan-node key generate --scheme sr25519 --password "your-password"

# Save to file
./target/release/titan-node key generate --scheme sr25519 --file my-account.key
```

### Generate Node Keys
```bash
# Generate node key
./target/release/titan-node key generate-node-key --file node.key

# Inspect node key
./target/release/titan-node key inspect-node-key --file node.key
```

### Import Keys
```bash
# Import account key
./target/release/titan-node key insert --scheme sr25519 --suri "your-mnemonic" --password "your-password"
```

## 📊 Monitoring

### Telemetry
The node sends telemetry to Polkadot telemetry:
```
wss://telemetry.polkadot.io/submit/ 0
```

### Prometheus Metrics
Enable Prometheus metrics:
```bash
./target/release/titan-node \
  --prometheus-external \
  --prometheus-port 9615
```

### Logging
Set log level:
```bash
RUST_LOG=info ./target/release/titan-node
RUST_LOG=debug ./target/release/titan-node
RUST_LOG=trace ./target/release/titan-node
```

## 🔗 RPC Endpoints

### HTTP RPC
- **Development**: http://127.0.0.1:9944
- **Local Testnet**: 
  - Alice: http://127.0.0.1:9944
  - Bob: http://127.0.0.1:9945
  - Charlie: http://127.0.0.1:9946
  - Dave: http://127.0.0.1:9947

### WebSocket RPC
- **Development**: ws://127.0.0.1:9944
- **Local Testnet**: ws://127.0.0.1:9944 (Alice)

## 🌐 Frontend Integration

### Polkadot.js Apps
1. Open https://polkadot.js.org/apps
2. Click "Settings" → "Developer"
3. Add custom types:
   ```json
   {
     "Address": "AccountId",
     "LookupSource": "AccountId"
   }
   ```
4. Connect to: ws://127.0.0.1:9944

### Custom Frontend
The React frontend connects to the node via WebSocket:
```javascript
import { ApiPromise, WsProvider } from '@polkadot/api';

const wsProvider = new WsProvider('ws://127.0.0.1:9944');
const api = await ApiPromise.create({ provider: wsProvider });
```

## 🛠️ Development

### Adding Custom Pallets
1. Create pallet in `src/pallets/`
2. Add to runtime in `src/runtime/lib.rs`
3. Update `Cargo.toml` dependencies
4. Rebuild: `cargo build --release`

### Smart Contracts
The runtime supports ink! smart contracts:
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
# Run unit tests
cargo test

# Run integration tests
cargo test --test integration_tests

# Run benchmarks
cargo run --release --bin titan-node -- benchmark
```

## 🔒 Security

### Validator Security
- Use dedicated servers for validators
- Keep private keys secure
- Monitor node performance
- Regular updates and patches

### Network Security
- Firewall configuration
- DDoS protection
- Regular security audits
- Backup strategies

## 📚 Troubleshooting

### Common Issues

1. **Port already in use**
   ```bash
   # Check what's using the port
   lsof -i :9944
   
   # Kill the process
   kill -9 <PID>
   ```

2. **Database corruption**
   ```bash
   # Remove corrupted database
   rm -rf ./data/dev/chains/
   
   # Restart node
   ./scripts/start-dev.sh
   ```

3. **Memory issues**
   ```bash
   # Increase memory limits
   export RUSTFLAGS="-C link-arg=-Wl,-rpath,$(rustc --print sysroot)/lib"
   ```

4. **Connection issues**
   ```bash
   # Check if node is running
   ps aux | grep titan-node
   
   # Check logs
   tail -f ./data/dev/logs/node.log
   ```

### Performance Optimization

1. **Database optimization**
   ```bash
   # Use RocksDB
   --database rocksdb
   
   # Optimize cache
   --state-cache-size 0
   --max-runtime-instances 8
   ```

2. **Network optimization**
   ```bash
   # Increase connection limits
   --max-parallel-downloads 5
   --max-download-queue-size 100
   ```

## 📞 Support

For issues and questions:
- GitHub Issues: [Repository Issues]
- Documentation: [Project Wiki]
- Community: [Discord/Telegram]

## 📄 License

MIT License - see LICENSE file for details.
