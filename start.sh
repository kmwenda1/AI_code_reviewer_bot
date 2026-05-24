#!/bin/bash

# AI Code Review Bot - Quick Start Script
# Usage: ./start.sh [local|docker|build]

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

check_env_file() {
    if [ ! -f ".env" ]; then
        print_warning ".env file not found"
        print_header "Setting up environment"
        cp .env.example .env
        print_success "Created .env from template"
        echo -e "${YELLOW}Please edit .env with your credentials:${NC}"
        echo "  - SPRING_AI_OPENAI_API_KEY"
        echo "  - GITHUB_APP_ID"
        echo "  - GITHUB_APP_PRIVATE_KEY"
        echo "  - GITHUB_APP_WEBHOOK_SECRET"
        return 1
    fi
    return 0
}

start_local() {
    print_header "Starting Local Development"

    check_env_file || return 1

    if ! command -v mvn &> /dev/null; then
        print_error "Maven is not installed"
        echo "Install with: sudo apt install maven -y"
        return 1
    fi

    if ! command -v docker &> /dev/null; then
        print_warning "Docker not found, starting PostgreSQL locally (requires brew/apt)"
        # User will need to start PostgreSQL manually
    else
        print_header "Starting PostgreSQL..."
        docker compose up -d postgres
        sleep 3
    fi

    print_header "Building project..."
    mvn clean install

    print_header "Starting Spring Boot application..."
    mvn spring-boot:run
}

start_docker() {
    print_header "Starting with Docker Compose"

    check_env_file || return 1

    if ! command -v docker compose &> /dev/null && ! command -v docker &> /dev/null; then
        print_error "Docker/Docker Compose is not installed"
        echo "Install Docker Desktop: https://www.docker.com/products/docker-desktop"
        return 1
    fi

    print_success "Building Docker image..."
    docker compose up --build -d

    print_success "Services starting..."
    sleep 3

    print_header "Service Status"
    docker compose ps

    echo ""
    print_success "Application available at: http://localhost:8080"
    print_success "Swagger UI: http://localhost:8080/swagger-ui.html"
    print_success "PostgreSQL: localhost:5432"
    echo ""
    echo "View logs: docker compose logs -f app"
}

build_only() {
    print_header "Building Docker Image"

    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed"
        return 1
    fi

    docker build -t ai-code-review-bot:latest .
    print_success "Image built: ai-code-review-bot:latest"
}

stop_docker() {
    print_header "Stopping Docker Services"
    docker compose down
    print_success "Services stopped"
}

show_help() {
    echo "AI Code Review Bot - Quick Start Script"
    echo ""
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  local       - Start local development with Maven"
    echo "  docker      - Start all services with Docker Compose"
    echo "  build       - Build Docker image only"
    echo "  stop        - Stop Docker services"
    echo "  help        - Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 docker   # Full stack with Docker"
    echo "  $0 local    # Local development"
}

# Main
case "${1:-help}" in
    local)
        start_local
        ;;
    docker)
        start_docker
        ;;
    build)
        build_only
        ;;
    stop)
        stop_docker
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        show_help
        exit 1
        ;;
esac

