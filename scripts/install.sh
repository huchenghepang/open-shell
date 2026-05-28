#!/bin/bash
# install.sh - Installation script for Open-Shell

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Print colored output
print_success() {
    echo -e "${GREEN}$1${NC}"
}

print_warning() {
    echo -e "${YELLOW}$1${NC}"
}

print_error() {
    echo -e "${RED}$1${NC}"
}

print_info() {
    echo "$1"
}

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Default installation directory
INSTALL_PREFIX="${INSTALL_PREFIX:-/usr/local}"

# Check if running as root for system-wide installation
check_permissions() {
    if [[ "$INSTALL_PREFIX" == /usr* ]] && [[ "$EUID" -ne 0 ]]; then
        print_error "Error: Installing to $INSTALL_PREFIX requires root privileges."
        print_info "Please run with sudo or set INSTALL_PREFIX to a user-writable directory."
        print_info "Example: INSTALL_PREFIX=\$HOME/open-shell ./install.sh"
        exit 1
    fi
}

# Create necessary directories
create_directories() {
    print_info "Creating installation directories..."
    
    mkdir -p "$INSTALL_PREFIX"/{bin,lib/open-shell}
    
    # Create module directories
    mkdir -p "$INSTALL_PREFIX"/lib/open-shell/{backup,deploy,monitor}
    
    print_success "Directories created successfully."
}

# Install library files
install_libraries() {
    print_info "Installing library files..."
    
    cp "$PROJECT_ROOT"/lib/*.sh "$INSTALL_PREFIX"/lib/open-shell/ 2>/dev/null || true
    
    print_success "Library files installed."
}

# Install module files
install_modules() {
    print_info "Installing module files..."
    
    # Copy module files to appropriate directories
    cp "$PROJECT_ROOT"/modules/backup/*.sh "$INSTALL_PREFIX"/lib/open-shell/ 2>/dev/null || true
    cp "$PROJECT_ROOT"/modules/deploy/*.sh "$INSTALL_PREFIX"/lib/open-shell/ 2>/dev/null || true
    cp "$PROJECT_ROOT"/modules/monitor/*.sh "$INSTALL_PREFIX"/lib/open-shell/ 2>/dev/null || true
    
    print_success "Module files installed."
}

# Install binary files
install_binaries() {
    print_info "Installing binary files..."
    
    cp "$PROJECT_ROOT"/bin/*.sh "$INSTALL_PREFIX"/bin/
    
    # Make binaries executable
    chmod +x "$INSTALL_PREFIX"/bin/*.sh
    
    print_success "Binary files installed and made executable."
}

# Create symlinks for easier access
create_symlinks() {
    print_info "Creating convenient symlinks..."
    
    # Create symlinks without .sh extension for easier execution
    for script in "$INSTALL_PREFIX"/bin/*.sh; do
        local basename=$(basename "$script" .sh)
        ln -sf "$(basename "$script")" "$INSTALL_PREFIX"/bin/"$basename" 2>/dev/null || true
    done
    
    print_success "Symlinks created."
}

# Display installation summary
show_summary() {
    print_success "Open-Shell installation completed successfully!"
    echo
    print_info "Installed to: $INSTALL_PREFIX"
    print_info "Libraries: $INSTALL_PREFIX/lib/open-shell"
    print_info "Binaries: $INSTALL_PREFIX/bin"
    echo
    print_info "To use Open-Shell in your scripts:"
    print_info "  source $INSTALL_PREFIX/lib/open-shell/logging.sh"
    echo
    print_info "To use the command-line tools:"
    print_info "  $INSTALL_PREFIX/bin/setup.sh help"
    echo
    print_success "Installation finished!"
}

# Uninstall Open-Shell
uninstall() {
    print_info "Uninstalling Open-Shell..."
    
    # Remove installed files
    rm -rf "$INSTALL_PREFIX"/lib/open-shell
    rm -f "$INSTALL_PREFIX"/bin/setup.sh
    rm -f "$INSTALL_PREFIX"/bin/utils.sh
    rm -f "$INSTALL_PREFIX"/bin/setup
    rm -f "$INSTALL_PREFIX"/bin/utils
    
    print_success "Open-Shell uninstalled successfully."
}

# Parse command line arguments
case "${1:-install}" in
    "install")
        print_info "Starting Open-Shell installation..."
        check_permissions
        create_directories
        install_libraries
        install_modules
        install_binaries
        create_symlinks
        show_summary
        ;;
    "uninstall")
        uninstall
        ;;
    *)
        print_error "Usage: $0 [install|uninstall]"
        exit 1
        ;;
esac