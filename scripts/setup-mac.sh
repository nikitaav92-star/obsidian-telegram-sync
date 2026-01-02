#!/bin/bash
set -e

# ============================================
# Obsidian Telegram Sync - macOS Setup Script
# ============================================
# This script sets up Syncthing on macOS for syncing with VPS
# Run as: bash setup-mac.sh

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

# Check if running on macOS
check_os() {
    print_header "Checking Operating System"
    if [[ "$OSTYPE" != "darwin"* ]]; then
        print_error "This script must be run on macOS!"
        print_warning "For Linux VPS, use setup-vps.sh instead"
        exit 1
    fi
    print_success "Running on macOS"
}

# Install Homebrew if not present
install_homebrew() {
    print_header "Checking Homebrew Installation"

    if command -v brew &> /dev/null; then
        print_success "Homebrew is already installed"
    else
        print_warning "Homebrew not found. Installing..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

        # Add to PATH for Apple Silicon Macs
        if [[ -f /opt/homebrew/bin/brew ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        fi

        print_success "Homebrew installed successfully"
    fi
}

# Install Syncthing
install_syncthing() {
    print_header "Installing Syncthing"

    if command -v syncthing &> /dev/null; then
        print_success "Syncthing is already installed: $(syncthing --version | head -1)"
    else
        print_warning "Installing Syncthing..."
        brew install syncthing
        print_success "Syncthing installed successfully"
    fi
}

# Create Obsidian directory
setup_directories() {
    print_header "Setting Up Obsidian Directory"

    DEFAULT_PATH="$HOME/Obsidian"

    echo -e "Where would you like to store your Obsidian vault?"
    read -p "Path [$DEFAULT_PATH]: " OBSIDIAN_PATH
    OBSIDIAN_PATH=${OBSIDIAN_PATH:-$DEFAULT_PATH}

    # Expand ~ to home directory
    OBSIDIAN_PATH="${OBSIDIAN_PATH/#\~/$HOME}"

    if [ -d "$OBSIDIAN_PATH" ]; then
        print_warning "Directory already exists: $OBSIDIAN_PATH"
    else
        mkdir -p "$OBSIDIAN_PATH"
        print_success "Created directory: $OBSIDIAN_PATH"
    fi

    # Create vault subdirectory
    VAULT_PATH="$OBSIDIAN_PATH/vault"
    if [ ! -d "$VAULT_PATH" ]; then
        mkdir -p "$VAULT_PATH"
        print_success "Created vault directory: $VAULT_PATH"
    fi

    # Save path for later reference
    echo "$VAULT_PATH" > "$HOME/.obsidian-sync-path"
}

# Start Syncthing service
start_syncthing() {
    print_header "Starting Syncthing Service"

    # Check if already running
    if pgrep -x "syncthing" > /dev/null; then
        print_success "Syncthing is already running"
    else
        # Start as background service
        brew services start syncthing
        print_success "Syncthing service started"

        # Wait for it to start
        sleep 3
    fi

    # Verify it's running
    if pgrep -x "syncthing" > /dev/null; then
        print_success "Syncthing is running"
    else
        print_warning "Syncthing may not have started. Try: brew services restart syncthing"
    fi
}

# Get local Device ID
get_device_id() {
    print_header "Getting Local Device ID"

    sleep 2

    # Try to get device ID
    LOCAL_ID=$(syncthing cli show system 2>/dev/null | grep "myID" | cut -d'"' -f4 || echo "")

    if [ -n "$LOCAL_ID" ]; then
        print_success "Your Mac's Device ID:"
        echo ""
        echo -e "${YELLOW}$LOCAL_ID${NC}"
        echo ""
    else
        print_warning "Could not get Device ID automatically"
        print_warning "Get it from: http://127.0.0.1:8384 → Actions → Show ID"
    fi
}

# Print setup instructions
print_instructions() {
    print_header "Setup Complete!"

    VAULT_PATH=$(cat "$HOME/.obsidian-sync-path" 2>/dev/null || echo "$HOME/Obsidian/vault")

    echo -e "${GREEN}Syncthing is now installed and running!${NC}\n"

    echo -e "${BLUE}Local Syncthing GUI:${NC}"
    echo "  http://127.0.0.1:8384"
    echo ""

    echo -e "${BLUE}Your Obsidian Vault Path:${NC}"
    echo "  $VAULT_PATH"
    echo ""

    echo -e "${BLUE}Next Steps - Connect to VPS:${NC}"
    echo ""
    echo "  1. Open Syncthing GUI: http://127.0.0.1:8384"
    echo ""
    echo "  2. Add Remote Device (VPS):"
    echo "     - Click 'Add Remote Device'"
    echo "     - Enter the VPS Device ID (from VPS Syncthing GUI)"
    echo "     - Name it: 'VPS' or 'Obsidian Server'"
    echo "     - Click 'Save'"
    echo ""
    echo "  3. Add Shared Folder:"
    echo "     - Click 'Add Folder'"
    echo "     - Folder Label: 'obsidian-vault'"
    echo "     - Folder Path: $VAULT_PATH"
    echo "     - In 'Sharing' tab, select your VPS device"
    echo "     - Click 'Save'"
    echo ""
    echo "  4. Accept on VPS:"
    echo "     - Open VPS Syncthing GUI"
    echo "     - Accept the device connection request"
    echo "     - Accept the folder share request"
    echo "     - Set the folder path to: /var/syncthing/obsidian-vault"
    echo ""
    echo "  5. Open in Obsidian:"
    echo "     - Download Obsidian from https://obsidian.md"
    echo "     - Open Obsidian"
    echo "     - Select 'Open folder as vault'"
    echo "     - Choose: $VAULT_PATH"
    echo ""

    echo -e "${BLUE}Useful Commands:${NC}"
    echo "  brew services list              # Check service status"
    echo "  brew services restart syncthing # Restart Syncthing"
    echo "  brew services stop syncthing    # Stop Syncthing"
    echo "  open http://127.0.0.1:8384      # Open Syncthing GUI"
    echo ""

    echo -e "${YELLOW}Troubleshooting:${NC}"
    echo "  - If devices don't connect, check firewall settings"
    echo "  - Ensure VPS ports 22000 and 21027 are open"
    echo "  - Check Syncthing logs in GUI for errors"
}

# Open Syncthing GUI
open_gui() {
    print_header "Opening Syncthing GUI"

    read -p "Open Syncthing GUI in browser? (Y/n): " open_browser
    if [[ $open_browser != [nN] ]]; then
        open "http://127.0.0.1:8384"
        print_success "Opened Syncthing GUI"
    fi
}

# Main execution
main() {
    print_header "Obsidian Telegram Sync - macOS Setup"

    check_os
    install_homebrew
    install_syncthing
    setup_directories
    start_syncthing
    get_device_id
    print_instructions
    open_gui
}

# Run main function
main
