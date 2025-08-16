#!/bin/bash

# TiTan Local Testnet Stop Script
echo "🛑 Stopping TiTan Local Testnet..."

# Function to stop validator by PID file
stop_validator() {
    local validator_name=$1
    local pid_file="./data/local/$validator_name/validator.pid"
    
    if [ -f "$pid_file" ]; then
        local pid=$(cat "$pid_file")
        if ps -p $pid > /dev/null 2>&1; then
            echo "Stopping $validator_name validator (PID: $pid)..."
            kill $pid
            sleep 2
            if ps -p $pid > /dev/null 2>&1; then
                echo "Force killing $validator_name validator..."
                kill -9 $pid
            fi
            echo "✅ $validator_name validator stopped"
        else
            echo "⚠️  $validator_name validator not running"
        fi
        rm -f "$pid_file"
    else
        echo "⚠️  PID file not found for $validator_name"
    fi
}

# Stop all validators
echo "Stopping all validators..."

stop_validator "alice"
stop_validator "bob"
stop_validator "charlie"
stop_validator "dave"

# Kill any remaining titan-node processes
echo "Cleaning up any remaining titan-node processes..."
pkill -f "titan-node" 2>/dev/null || true

echo ""
echo "✅ All validators stopped successfully!"
echo ""
echo "📁 Data directories preserved:"
echo "   ./data/local/alice/"
echo "   ./data/local/bob/"
echo "   ./data/local/charlie/"
echo "   ./data/local/dave/"
echo ""
echo "💡 To start again, run: ./scripts/start-local.sh"
