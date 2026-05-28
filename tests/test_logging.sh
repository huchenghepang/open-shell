#!/bin/bash
# test_logging.sh - Tests for logging functionality

# Source the logging library
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$(dirname "$SCRIPT_DIR")/lib"

source "$LIB_DIR/logging.sh"

# Test log_info function
test_log_info() {
    echo "Testing log_info function..."
    log_info "This is a test info message"
    
    # Capture output to verify
    local output=$(log_info "Test message" 2>&1)
    if [[ "$output" =~ "INFO" && "$output" =~ "Test message" ]]; then
        echo "✓ log_info test PASSED"
        return 0
    else
        echo "✗ log_info test FAILED"
        return 1
    fi
}

# Test log_error function
test_log_error() {
    echo "Testing log_error function..."
    log_error "This is a test error message"
    
    # Capture output to verify
    local output=$(log_error "Test error" 2>&1)
    if [[ "$output" =~ "ERROR" && "$output" =~ "Test error" ]]; then
        echo "✓ log_error test PASSED"
        return 0
    else
        echo "✗ log_error test FAILED"
        return 1
    fi
}

# Test log_warning function
test_log_warning() {
    echo "Testing log_warning function..."
    log_warning "This is a test warning message"
    
    # Capture output to verify
    local output=$(log_warning "Test warning" 2>&1)
    if [[ "$output" =~ "WARNING" && "$output" =~ "Test warning" ]]; then
        echo "✓ log_warning test PASSED"
        return 0
    else
        echo "✗ log_warning test FAILED"
        return 1
    fi
}

# Test log_debug function
test_log_debug() {
    echo "Testing log_debug function..."
    
    # With DEBUG enabled
    export DEBUG=1
    local debug_output=$(log_debug "Debug message" 2>&1)
    if [[ -n "$debug_output" && "$debug_output" =~ "DEBUG" && "$debug_output" =~ "Debug message" ]]; then
        echo "✓ log_debug test with DEBUG=1 PASSED"
    else
        echo "✗ log_debug test with DEBUG=1 FAILED"
        return 1
    fi
    
    # With DEBUG disabled
    unset DEBUG
    local debug_disabled=$(log_debug "Should not appear" 2>&1)
    if [[ -z "$debug_disabled" ]]; then
        echo "✓ log_debug test with DEBUG=0 PASSED"
        return 0
    else
        echo "✗ log_debug test with DEBUG=0 FAILED"
        return 1
    fi
}

# Run all tests
echo "Running logging tests..."
echo ""

test_log_info
test_log_error
test_log_warning
test_log_debug

echo ""
echo "Logging tests completed!"