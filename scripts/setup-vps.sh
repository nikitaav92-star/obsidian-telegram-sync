#!/bin/bash
set -e

# ============================================
# Obsidian Telegram Sync - VPS Setup Script
# ============================================
# This script sets up the entire system on a Linux VPS
# Run as: bash setup-vps.sh

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_header() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Check if running on Linux
check_os() {
    print_header "Checking Operating System"
    if [[ "$OSTYPE" != "linux-gnu"* ]]; then
        print_error "This script must be run on Linux!"
        print_warning "For macOS, use setup-mac.sh instead"
        exit 1
    fi
    print_success "Running on Linux"
}

# Install Docker if not present
install_docker() {
    print_header "Checking Docker Installation"

    if command -v docker &> /dev/null; then
        print_success "Docker is already installed: $(docker --version)"
    else
        print_warning "Docker not found. Installing..."

        # Update package index
        sudo apt-get update

        # Install prerequisites
        sudo apt-get install -y \
            ca-certificates \
            curl \
            gnupg \
            lsb-release

        # Add Docker's official GPG key
        sudo mkdir -p /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

        # Set up repository
        echo \
            "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
            $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

        # Install Docker Engine
        sudo apt-get update
        sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

        # Add current user to docker group
        sudo usermod -aG docker $USER

        print_success "Docker installed successfully"
        print_warning "You may need to log out and back in for docker group changes to take effect"
    fi

    # Check Docker Compose
    if docker compose version &> /dev/null; then
        print_success "Docker Compose is available: $(docker compose version --short)"
    else
        print_error "Docker Compose not available"
        exit 1
    fi
}

# Create working directory
setup_directories() {
    print_header "Setting Up Directories"

    WORK_DIR="$HOME/obsidian-system"

    if [ -d "$WORK_DIR" ]; then
        print_warning "Directory $WORK_DIR already exists"
        read -p "Do you want to continue and potentially overwrite files? (y/N): " confirm
        if [[ $confirm != [yY] ]]; then
            print_error "Setup cancelled"
            exit 1
        fi
    fi

    mkdir -p "$WORK_DIR"
    print_success "Created working directory: $WORK_DIR"

    # Get script directory (where repo was cloned)
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

    # Copy files
    print_success "Copying configuration files..."
    cp -r "$SCRIPT_DIR/docker/"* "$WORK_DIR/"
    cp -r "$SCRIPT_DIR/n8n-workflows" "$WORK_DIR/"

    # Copy and rename vault template
    if [ -d "$WORK_DIR/obsidian-vault" ]; then
        print_warning "obsidian-vault already exists, skipping copy"
    else
        cp -r "$SCRIPT_DIR/vault-template" "$WORK_DIR/obsidian-vault"
        print_success "Created obsidian-vault from template"
    fi

    # Set permissions
    chmod -R 755 "$WORK_DIR/obsidian-vault"

    print_success "Directory setup complete"
}

# Generate random string
generate_random_string() {
    local length=${1:-32}
    openssl rand -hex $((length/2)) 2>/dev/null || cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w $length | head -n 1
}

# Configure environment
configure_env() {
    print_header "Configuring Environment"

    WORK_DIR="$HOME/obsidian-system"
    ENV_FILE="$WORK_DIR/.env"

    # Copy example if .env doesn't exist
    if [ ! -f "$ENV_FILE" ]; then
        cp "$WORK_DIR/.env.example" "$ENV_FILE"
    fi

    # Get VPS IP
    VPS_IP=$(curl -s ifconfig.me 2>/dev/null || curl -s icanhazip.com 2>/dev/null || echo "YOUR_VPS_IP")
    print_success "Detected VPS IP: $VPS_IP"

    echo ""
    echo -e "${YELLOW}Please provide the following information:${NC}"
    echo ""

    # Telegram Bot Token
    read -p "Telegram Bot Token (from @BotFather): " TELEGRAM_TOKEN
    if [ -z "$TELEGRAM_TOKEN" ]; then
        print_error "Telegram Bot Token is required!"
        exit 1
    fi

    # OpenAI API Key
    read -p "OpenAI API Key (sk-...): " OPENAI_KEY
    if [ -z "$OPENAI_KEY" ]; then
        print_error "OpenAI API Key is required!"
        exit 1
    fi

    # n8n Password
    read -p "n8n Admin Password (leave empty to generate): " N8N_PASSWORD
    if [ -z "$N8N_PASSWORD" ]; then
        N8N_PASSWORD=$(generate_random_string 16)
        print_success "Generated n8n password: $N8N_PASSWORD"
    fi

    # Generate encryption key
    N8N_ENCRYPTION_KEY=$(generate_random_string 32)

    # Update .env file
    sed -i "s|TELEGRAM_BOT_TOKEN=.*|TELEGRAM_BOT_TOKEN=$TELEGRAM_TOKEN|" "$ENV_FILE"
    sed -i "s|OPENAI_API_KEY=.*|OPENAI_API_KEY=$OPENAI_KEY|" "$ENV_FILE"
    sed -i "s|N8N_BASIC_AUTH_PASSWORD=.*|N8N_BASIC_AUTH_PASSWORD=$N8N_PASSWORD|" "$ENV_FILE"
    sed -i "s|N8N_ENCRYPTION_KEY=.*|N8N_ENCRYPTION_KEY=$N8N_ENCRYPTION_KEY|" "$ENV_FILE"
    sed -i "s|WEBHOOK_URL=.*|WEBHOOK_URL=http://$VPS_IP:5678/|" "$ENV_FILE"

    print_success "Environment configured"

    # Save credentials to a secure file
    CREDS_FILE="$WORK_DIR/.credentials"
    cat > "$CREDS_FILE" << EOF
# Obsidian Telegram Sync - Credentials
# Generated: $(date)
# KEEP THIS FILE SECURE!

n8n URL: http://$VPS_IP:5678
n8n Username: admin
n8n Password: $N8N_PASSWORD

Syncthing URL: http://$VPS_IP:8384

VPS IP: $VPS_IP
EOF
    chmod 600 "$CREDS_FILE"
    print_success "Credentials saved to $CREDS_FILE"
}

# Start services
start_services() {
    print_header "Starting Services"

    WORK_DIR="$HOME/obsidian-system"
    cd "$WORK_DIR"

    # Pull images first
    print_success "Pulling Docker images..."
    docker compose pull

    # Start services
    print_success "Starting containers..."
    docker compose up -d

    # Wait for services to be ready
    print_success "Waiting for services to start..."
    sleep 10

    # Check health
    if docker compose ps | grep -q "healthy\|running"; then
        print_success "Services are running"
    else
        print_warning "Services may still be starting. Check with: docker compose ps"
    fi
}

# Get Syncthing Device ID
get_syncthing_id() {
    print_header "Getting Syncthing Device ID"

    # Wait for syncthing to generate config
    sleep 5

    # Try to get device ID from API
    DEVICE_ID=$(docker exec syncthing syncthing cli show system 2>/dev/null | grep "myID" | cut -d'"' -f4 || echo "")

    if [ -z "$DEVICE_ID" ]; then
        print_warning "Could not get Device ID automatically"
        print_warning "Get it from Syncthing GUI: http://YOUR_VPS_IP:8384 → Actions → Show ID"
    else
        print_success "Syncthing Device ID: $DEVICE_ID"
    fi
}

# Print summary
print_summary() {
    print_header "Setup Complete!"

    WORK_DIR="$HOME/obsidian-system"
    VPS_IP=$(curl -s ifconfig.me 2>/dev/null || echo "YOUR_VPS_IP")

    echo -e "${GREEN}Your system is now running!${NC}\n"

    echo -e "${BLUE}Access URLs:${NC}"
    echo "  n8n:       http://$VPS_IP:5678"
    echo "  Syncthing: http://$VPS_IP:8384"
    echo ""

    echo -e "${BLUE}Credentials:${NC}"
    echo "  See: $WORK_DIR/.credentials"
    echo ""

    echo -e "${BLUE}Next Steps:${NC}"
    echo "  1. Open n8n at http://$VPS_IP:5678"
    echo "  2. Login with username 'admin' and your password"
    echo "  3. Import workflow from: $WORK_DIR/n8n-workflows/telegram_to_obsidian.json"
    echo "  4. Configure Telegram and OpenAI credentials in n8n"
    echo "  5. Activate the workflow"
    echo "  6. Open Syncthing at http://$VPS_IP:8384"
    echo "  7. Note the Device ID for Mac setup"
    echo ""

    echo -e "${BLUE}Useful Commands:${NC}"
    echo "  cd $WORK_DIR"
    echo "  docker compose ps      # Check status"
    echo "  docker compose logs -f # View logs"
    echo "  docker compose restart # Restart services"
    echo ""

    echo -e "${YELLOW}Documentation:${NC}"
    echo "  See docs/ folder for detailed setup instructions"
}

# Main execution
main() {
    print_header "Obsidian Telegram Sync - VPS Setup"

    check_os
    install_docker
    setup_directories
    configure_env
    start_services
    get_syncthing_id
    print_summary
}

# Run main function
main
