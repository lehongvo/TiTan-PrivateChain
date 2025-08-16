#!/bin/bash

# TiTan Private Chain Management Script

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PRIVATE_KEY="8bdbcf66b92bf66d910d535124badfe77660ea116c2bd40c75e104c6609d4245"
NETWORK_NAME="TiTan"
TOKEN_SYMBOL="TITAN"

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}  TiTan Private Chain Manager${NC}"
    echo -e "${BLUE}================================${NC}"
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose is not installed"
        exit 1
    fi
    
    if ! command -v rustc &> /dev/null; then
        print_warning "Rust is not installed (needed for local build)"
    fi
    
    print_status "All prerequisites satisfied"
}

# Function to build the project
build_project() {
    print_status "Building TiTan Private Chain..."
    
    if [ -f "./build.sh" ]; then
        ./build.sh
    else
        print_error "Build script not found"
        exit 1
    fi
}

# Function to deploy with Docker
deploy_docker() {
    print_status "Deploying with Docker..."
    
    if [ -f "./scripts/deploy.sh" ]; then
        ./scripts/deploy.sh
    else
        print_error "Deploy script not found"
        exit 1
    fi
}

# Function to start services
start_services() {
    print_status "Starting services..."
    docker-compose up -d
    print_status "Services started"
}

# Function to stop services
stop_services() {
    print_status "Stopping services..."
    docker-compose down
    print_status "Services stopped"
}

# Function to restart services
restart_services() {
    print_status "Restarting services..."
    docker-compose restart
    print_status "Services restarted"
}

# Function to view logs
view_logs() {
    local service=$1
    if [ -z "$service" ]; then
        print_status "Viewing all logs..."
        docker-compose logs -f
    else
        print_status "Viewing logs for $service..."
        docker-compose logs -f $service
    fi
}

# Function to check status
check_status() {
    print_status "Checking service status..."
    docker-compose ps
    
    echo ""
    print_status "Testing endpoints..."
    
    # Test RPC
    if curl -s http://localhost:9944 > /dev/null 2>&1; then
        print_status "✅ RPC endpoint: http://localhost:9944"
    else
        print_error "❌ RPC endpoint not accessible"
    fi
    
    # Test Blockscout
    if curl -s http://localhost:4000 > /dev/null 2>&1; then
        print_status "✅ Blockscout: http://localhost:4000"
    else
        print_error "❌ Blockscout not accessible"
    fi
    
    # Test Nginx
    if curl -s http://localhost > /dev/null 2>&1; then
        print_status "✅ Nginx proxy: http://localhost"
    else
        print_error "❌ Nginx proxy not accessible"
    fi
}

# Function to generate keys
generate_keys() {
    print_status "Generating keys..."
    
    if [ -f "./target/release/titan-node" ]; then
        mkdir -p keys
        
        # Generate account keys
        ./target/release/titan-node key generate --scheme sr25519 --file keys/validator.key
        ./target/release/titan-node key generate --scheme sr25519 --file keys/user1.key
        ./target/release/titan-node key generate --scheme sr25519 --file keys/user2.key
        
        # Generate node key
        ./target/release/titan-node key generate-node-key --file keys/node.key
        
        print_status "Keys generated in ./keys/ directory"
    else
        print_error "Node binary not found. Run build first."
    fi
}

# Function to show configuration
show_config() {
    print_status "TiTan Private Chain Configuration:"
    echo ""
    echo "Network Name: $NETWORK_NAME"
    echo "Token Symbol: $TOKEN_SYMBOL"
    echo "Private Key: $PRIVATE_KEY"
    echo "Chain ID: 42"
    echo "Block Time: 6 seconds"
    echo ""
    echo "Services:"
    echo "  - TiTan Node (RPC: 9944, P2P: 30333)"
    echo "  - Blockscout Explorer (Port: 4000)"
    echo "  - PostgreSQL Database"
    echo "  - Redis Cache"
    echo "  - Nginx Reverse Proxy (Port: 80)"
    echo ""
    echo "Endpoints:"
    echo "  - Explorer: http://localhost"
    echo "  - RPC: http://localhost/rpc/"
    echo "  - Metrics: http://localhost:9615"
}

# Function to clean up
cleanup() {
    print_warning "This will remove all data and containers. Are you sure? (y/N)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        print_status "Cleaning up..."
        docker-compose down -v
        docker system prune -f
        rm -rf data chains keys
        print_status "Cleanup completed"
    else
        print_status "Cleanup cancelled"
    fi
}

# Function to show help
show_help() {
    print_header
    echo ""
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  build       Build the project locally"
    echo "  deploy      Deploy with Docker"
    echo "  start       Start services"
    echo "  stop        Stop services"
    echo "  restart     Restart services"
    echo "  logs [SVC]  View logs (optional service name)"
    echo "  status      Check service status"
    echo "  keys        Generate keys"
    echo "  config      Show configuration"
    echo "  cleanup     Clean up all data"
    echo "  help        Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 deploy          # Deploy the entire stack"
    echo "  $0 logs blockscout # View Blockscout logs"
    echo "  $0 status          # Check all services"
    echo ""
}

# Main script logic
case "${1:-help}" in
    build)
        print_header
        check_prerequisites
        build_project
        ;;
    deploy)
        print_header
        check_prerequisites
        deploy_docker
        ;;
    start)
        print_header
        start_services
        ;;
    stop)
        print_header
        stop_services
        ;;
    restart)
        print_header
        restart_services
        ;;
    logs)
        print_header
        view_logs $2
        ;;
    status)
        print_header
        check_status
        ;;
    keys)
        print_header
        generate_keys
        ;;
    config)
        print_header
        show_config
        ;;
    cleanup)
        print_header
        cleanup
        ;;
    help|*)
        show_help
        ;;
esac
