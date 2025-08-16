#!/bin/bash

# TiTan Development Node Startup Script
echo "🚀 Starting TiTan Development Node..."

# Check if node binary exists
if [ ! -f "./target/release/titan-node" ]; then
    echo "❌ Node binary not found. Please run ./build.sh first."
    exit 1
fi

# Check if chain spec exists
if [ ! -f "./chains/dev/chain_spec.json" ]; then
    echo "❌ Chain specification not found. Please run ./build.sh first."
    exit 1
fi

# Create data directory
mkdir -p ./data/dev

echo "🔧 Starting development node with the following configuration:"
echo "   Chain: Development"
echo "   RPC Port: 9944"
echo "   WS Port: 9944"
echo "   Data Directory: ./data/dev"
echo "   Chain Spec: ./chains/dev/chain_spec.json"
echo ""

# Start the development node
./target/release/titan-node \
    --base-path ./data/dev \
    --chain ./chains/dev/chain_spec.json \
    --validator \
    --name "TiTan-Dev-Node" \
    --rpc-cors all \
    --rpc-methods unsafe \
    --rpc-external \
    --ws-external \
    --port 30333 \
    --rpc-port 9944 \
    --ws-port 9944 \
    --unsafe-rpc-external \
    --unsafe-ws-external \
    --pruning archive \
    --telemetry-url "wss://telemetry.polkadot.io/submit/ 0" \
    --execution native \
    --wasm-execution compiled \
    --database rocksdb \
    --state-cache-size 0 \
    --max-runtime-instances 8 \
    --runtime-cache-size 64 \
    --enable-offchain-indexing true
