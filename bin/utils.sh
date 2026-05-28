#!/bin/bash
# utils.sh - Utility functions entry point

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$(dirname "$SCRIPT_DIR")/lib"

# Source required libraries
source "$LIB_DIR/logging.sh"
source "$LIB_DIR/file_utils.sh"
source "$LIB_DIR/network.sh"

# Display disk usage for common directories
show_disk_usage() {
    log_info "Disk usage report:"
    df -h | grep -E '^Filesystem|/dev/' | head -10
}

# Display top 10 largest directories in a path
show_largest_dirs() {
    local path="${1:-/home}"
    log_info "Top 10 largest directories in $path:"
    du -h "$path" 2>/dev/null | sort -hr | head -10
}

# Check connectivity to common hosts
check_connectivity() {
    log_info "Checking connectivity..."
    local hosts=("google.com" "github.com" "8.8.8.8")
    
    for host in "${hosts[@]}"; do
        if ping_host "$host"; then
            log_info "✓ $host is reachable"
        else
            log_warning "✗ $host is not reachable"
        fi
    done
}

# Parse command line options
case "${1:-disk}" in
    "disk")
        show_disk_usage
        ;;
    "largest")
        show_largest_dirs "${2:-/home}"
        ;;
    "connectivity")
        check_connectivity
        ;;
    *)
        echo "Usage: $0 [disk|largest [path]|connectivity]"
        exit 1
        ;;
esac