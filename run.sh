#!/bin/bash

# Multi-Language Performance Comparison
# Build and Run Script

set -e

echo "🚀 Multi-Language Performance Comparison Setup"
echo "=============================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if Docker is running
check_docker() {
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker first."
        exit 1
    fi
    print_success "Docker is running"
}

# Function to build all services
build_all() {
    print_status "Building all services..."
    docker compose build --parallel
    print_success "All services built successfully"
}

# Function to start all services
start_all() {
    print_status "Starting all services..."
    docker compose up -d go-server nodejs-server python-server ruby-server php-server
    print_success "All services started"
    
    print_status "Waiting for services to be ready..."
    sleep 10
    
    # Health check
    check_services
}

# Function to check service health
check_services() {
    print_status "Checking service health..."
    
    services=(
        "Go:8081"
        "Node.js:8082" 
        "Python:8083"
        "Ruby:8084"
        "PHP:8085"
    )
    
    for service in "${services[@]}"; do
        name=$(echo $service | cut -d: -f1)
        port=$(echo $service | cut -d: -f2)
        
        if curl -f -s "http://localhost:$port/hello" > /dev/null; then
            print_success "$name service is healthy (port $port)"
        else
            print_warning "$name service is not responding (port $port)"
        fi
    done
}

# Function to run benchmarks
run_benchmarks() {
    print_status "Running benchmarks..."
    docker compose --profile benchmark run --rm benchmark bash -c "
        echo 'Starting benchmark suite...'
        mkdir -p /benchmark/results
        ./run_benchmarks.sh
    "
    print_success "Benchmarks completed"
}

# Function to stop all services
stop_all() {
    print_status "Stopping all services..."
    docker compose down
    print_success "All services stopped"
}

# Function to clean up
cleanup() {
    print_status "Cleaning up..."
    docker compose down --volumes --remove-orphans
    docker system prune -f
    print_success "Cleanup completed"
}

# Function to view logs
view_logs() {
    if [ -z "$1" ]; then
        print_status "Showing logs for all services..."
        docker compose logs -f
    else
        print_status "Showing logs for $1..."
        docker compose logs -f "$1"
    fi
}

# Function to show help
show_help() {
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  build       Build all Docker images"
    echo "  start       Start all services"
    echo "  stop        Stop all services"
    echo "  restart     Restart all services"
    echo "  status      Check service status"
    echo "  benchmark   Run performance benchmarks"
    echo "  logs [svc]  Show logs (optionally for specific service)"
    echo "  cleanup     Stop services and clean up Docker resources"
    echo "  help        Show this help message"
    echo ""
    echo "Service names: go-server, nodejs-server, python-server, ruby-server, php-server"
}

# Main script logic
main() {
    case "${1:-help}" in
        "build")
            check_docker
            build_all
            ;;
        "start")
            check_docker
            build_all
            start_all
            ;;
        "stop")
            stop_all
            ;;
        "restart")
            stop_all
            check_docker
            build_all
            start_all
            ;;
        "status")
            check_services
            ;;
        "benchmark")
            check_docker
            run_benchmarks
            ;;
        "logs")
            view_logs "$2"
            ;;
        "cleanup")
            cleanup
            ;;
        "help"|"--help"|"-h")
            show_help
            ;;
        *)
            print_error "Unknown command: $1"
            show_help
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@"