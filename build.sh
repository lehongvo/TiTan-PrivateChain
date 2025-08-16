#!/bin/bash

# TiTan Private Chain Build Script
echo "🚀 Building TiTan Private Chain..."

# Check if Rust is installed
if ! command -v rustc &> /dev/null; then
    echo "❌ Rust is not installed. Please install Rust first:"
    echo "   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
    exit 1
fi

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is not installed. Please install Node.js first:"
    echo "   https://nodejs.org/"
    exit 1
fi

# Update Rust toolchain
echo "📦 Updating Rust toolchain..."
rustup update

# Install wasm target
echo "🔧 Installing wasm target..."
rustup target add wasm32-unknown-unknown

# Install cargo-contract for ink! smart contracts
echo "📦 Installing cargo-contract..."
cargo install cargo-contract --force

# Build the project
echo "🔨 Building TiTan node..."
cargo build --release

# Create necessary directories
echo "📁 Creating directories..."
mkdir -p chains/dev
mkdir -p chains/local
mkdir -p chains/mainnet
mkdir -p frontend

# Generate chain specifications
echo "⚙️  Generating chain specifications..."

# Development chain spec
./target/release/titan-node build-spec --chain=dev --raw > chains/dev/chain_spec.json

# Local testnet chain spec
./target/release/titan-node build-spec --chain=local --raw > chains/local/chain_spec.json

# Mainnet chain spec
./target/release/titan-node build-spec --chain=titan --raw > chains/mainnet/chain_spec.json

# Generate keys for development
echo "🔑 Generating development keys..."
./target/release/titan-node key generate --scheme sr25519 --password "titan123" --file chains/dev/alice.key
./target/release/titan-node key generate --scheme sr25519 --password "titan123" --file chains/dev/bob.key
./target/release/titan-node key generate --scheme sr25519 --password "titan123" --file chains/dev/charlie.key
./target/release/titan-node key generate --scheme sr25519 --password "titan123" --file chains/dev/dave.key

# Generate node keys
echo "🌐 Generating node keys..."
./target/release/titan-node key generate-node-key --file chains/dev/node_key

echo "✅ Build completed successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Start development node: ./scripts/start-dev.sh"
echo "2. Start local testnet: ./scripts/start-local.sh"
echo "3. Access Polkadot.js Apps: https://polkadot.js.org/apps"
echo "4. Connect to: ws://127.0.0.1:9944"
echo ""
echo "🔧 Available commands:"
echo "  ./target/release/titan-node --help"
echo "  ./target/release/titan-node key --help"
echo "  ./target/release/titan-node build-spec --help"
