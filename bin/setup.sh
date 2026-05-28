#!/bin/bash
# setup.sh - Main entry point for Open-Shell

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$(dirname "$SCRIPT_DIR")/lib"

# Source required libraries
source "$LIB_DIR/logging.sh"
source "$LIB_DIR/system.sh"

# Display help information
show_help() {
    cat << EOF
Open-Shell - A comprehensive shell library

Usage: $0 [COMMAND]

Commands:
  help      Show this help message
  version   Display version information
  info      Show system information
  test      Run basic functionality tests

Examples:
  $0 info
  $0 version

EOF
}

# Display version information
show_version() {
    echo "Open-Shell v1.0.0"
}

# Display system information
show_system_info() {
    log_info "System Information:"
    echo "OS: $(get_system_info os)"
    echo "Kernel: $(get_system_info kernel)"
    echo "Architecture: $(get_system_info arch)"
    echo "Uptime: $(get_system_info uptime)"
    echo "Memory Usage: $(get_memory_usage)%"
    echo "Root Disk Usage: $(get_disk_usage /)%"
}

# Run basic tests
run_tests() {
    log_info "Running basic functionality tests..."
    
    # Test logging
    log_info "Testing logging functionality..."
    
    # Test system info
    if get_system_info os >/dev/null 2>&1; then
        log_info "System info functions working"
    else
        log_error "System info functions failed"
        return 1
    fi
    
    log_info "All tests passed!"
    return 0
}

# Main execution logic
case "${1:-help}" in
    "help"|"--help"|"-h")
        show_help
        ;;
    "version"|"--version"|"-v")
        show_version
        ;;
    "info")
        show_system_info
        ;;
    "test")
        run_tests
        ;;
    *)
        log_error "Unknown command: $1"
        show_help
        exit 1
        ;;
esac