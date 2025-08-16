#!/bin/bash

# TiTan Local Testnet Startup Script
echo "🚀 Starting TiTan Local Testnet..."

# Check if node binary exists
if [ ! -f "./target/release/titan-node" ]; then
    echo "❌ Node binary not found. Please run ./build.sh first."
    exit 1
fi

# Check if chain spec exists
if [ ! -f "./chains/local/chain_spec.json" ]; then
    echo "❌ Chain specification not found. Please run ./build.sh first."
    exit 1
fi

# Create data directories
mkdir -p ./data/local/alice
mkdir -p ./data/local/bob
mkdir -p ./data/local/charlie
mkdir -p ./data/local/dave

echo "🔧 Starting local testnet with 4 validators:"
echo "   Alice: Port 30333, RPC 9944"
echo "   Bob: Port 30334, RPC 9945"
echo "   Charlie: Port 30335, RPC 9946"
echo "   Dave: Port 30336, RPC 9947"
echo ""

# Function to start a validator node
start_validator() {
    local name=$1
    local port=$2
    local rpc_port=$3
    local ws_port=$4
    local data_dir=$5
    local key_file=$6
    
    echo "Starting $name validator on port $port..."
    
    ./target/release/titan-node \
        --base-path "./data/local/$data_dir" \
        --chain "./chains/local/chain_spec.json" \
        --validator \
        --name "TiTan-$name" \
        --rpc-cors all \
        --rpc-methods unsafe \
        --rpc-external \
        --ws-external \
        --port $port \
        --rpc-port $rpc_port \
        --ws-port $ws_port \
        --unsafe-rpc-external \
        --unsafe-ws-external \
        --pruning archive \
        --execution native \
        --wasm-execution compiled \
        --database rocksdb \
        --state-cache-size 0 \
        --max-runtime-instances 8 \
        --runtime-cache-size 64 \
        --enable-offchain-indexing true \
        --bootnodes /ip4/127.0.0.1/tcp/30333/p2p/$(cat ./chains/dev/node_key) &
    
    echo "$name validator started with PID: $!"
    echo "$name" > "./data/local/$data_dir/validator.pid"
}

# Start Alice (first validator, no bootnodes)
echo "Starting Alice validator (first node)..."
./target/release/titan-node \
    --base-path "./data/local/alice" \
    --chain "./chains/local/chain_spec.json" \
    --validator \
    --name "TiTan-Alice" \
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
    --execution native \
    --wasm-execution compiled \
    --database rocksdb \
    --state-cache-size 0 \
    --max-runtime-instances 8 \
    --runtime-cache-size 64 \
    --enable-offchain-indexing true &

ALICE_PID=$!
echo "Alice validator started with PID: $ALICE_PID"
echo "alice" > "./data/local/alice/validator.pid"

# Wait a bit for Alice to start
sleep 5

# Get Alice's peer ID
ALICE_PEER_ID=$(./target/release/titan-node key inspect-node-key --file ./chains/dev/node_key 2>/dev/null || echo "QmAlice")

# Start other validators with Alice as bootnode
echo "Starting Bob validator..."
./target/release/titan-node \
    --base-path "./data/local/bob" \
    --chain "./chains/local/chain_spec.json" \
    --validator \
    --name "TiTan-Bob" \
    --rpc-cors all \
    --rpc-methods unsafe \
    --rpc-external \
    --ws-external \
    --port 30334 \
    --rpc-port 9945 \
    --ws-port 9945 \
    --unsafe-rpc-external \
    --unsafe-ws-external \
    --pruning archive \
    --execution native \
    --wasm-execution compiled \
    --database rocksdb \
    --state-cache-size 0 \
    --max-runtime-instances 8 \
    --runtime-cache-size 64 \
    --enable-offchain-indexing true \
    --bootnodes "/ip4/127.0.0.1/tcp/30333/p2p/$ALICE_PEER_ID" &

BOB_PID=$!
echo "Bob validator started with PID: $BOB_PID"
echo "bob" > "./data/local/bob/validator.pid"

echo "Starting Charlie validator..."
./target/release/titan-node \
    --base-path "./data/local/charlie" \
    --chain "./chains/local/chain_spec.json" \
    --validator \
    --name "TiTan-Charlie" \
    --rpc-cors all \
    --rpc-methods unsafe \
    --rpc-external \
    --ws-external \
    --port 30335 \
    --rpc-port 9946 \
    --ws-port 9946 \
    --unsafe-rpc-external \
    --unsafe-ws-external \
    --pruning archive \
    --execution native \
    --wasm-execution compiled \
    --database rocksdb \
    --state-cache-size 0 \
    --max-runtime-instances 8 \
    --runtime-cache-size 64 \
    --enable-offchain-indexing true \
    --bootnodes "/ip4/127.0.0.1/tcp/30333/p2p/$ALICE_PEER_ID" &

CHARLIE_PID=$!
echo "Charlie validator started with PID: $CHARLIE_PID"
echo "charlie" > "./data/local/charlie/validator.pid"

echo "Starting Dave validator..."
./target/release/titan-node \
    --base-path "./data/local/dave" \
    --chain "./chains/local/chain_spec.json" \
    --validator \
    --name "TiTan-Dave" \
    --rpc-cors all \
    --rpc-methods unsafe \
    --rpc-external \
    --ws-external \
    --port 30336 \
    --rpc-port 9947 \
    --ws-port 9947 \
    --unsafe-rpc-external \
    --unsafe-ws-external \
    --pruning archive \
    --execution native \
    --wasm-execution compiled \
    --database rocksdb \
    --state-cache-size 0 \
    --max-runtime-instances 8 \
    --runtime-cache-size 64 \
    --enable-offchain-indexing true \
    --bootnodes "/ip4/127.0.0.1/tcp/30333/p2p/$ALICE_PEER_ID" &

DAVE_PID=$!
echo "Dave validator started with PID: $DAVE_PID"
echo "dave" > "./data/local/dave/validator.pid"

echo ""
echo "✅ All validators started successfully!"
echo ""
echo "📋 Validator Information:"
echo "   Alice:   http://127.0.0.1:9944 (RPC) / ws://127.0.0.1:9944 (WS)"
echo "   Bob:     http://127.0.0.1:9945 (RPC) / ws://127.0.0.1:9945 (WS)"
echo "   Charlie: http://127.0.0.1:9946 (RPC) / ws://127.0.0.1:9946 (WS)"
echo "   Dave:    http://127.0.0.1:9947 (RPC) / ws://127.0.0.1:9947 (WS)"
echo ""
echo "🌐 Access Polkadot.js Apps: https://polkadot.js.org/apps"
echo "   Connect to: ws://127.0.0.1:9944"
echo ""
echo "🛑 To stop all validators, run: ./scripts/stop-local.sh"
echo "📊 To view logs, check: ./data/local/*/validator.pid"
