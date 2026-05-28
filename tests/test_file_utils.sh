#!/bin/bash
# test_file_utils.sh - Tests for file utilities functionality

# Source the file utilities library
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$(dirname "$SCRIPT_DIR")/lib"
FIXTURES_DIR="$SCRIPT_DIR/fixtures"

source "$LIB_DIR/file_utils.sh"

# Create test fixtures
setup_test_fixtures() {
    mkdir -p "$FIXTURES_DIR"
    echo "test content" > "$FIXTURES_DIR/sample_file.txt"
    mkdir -p "$FIXTURES_DIR/sample_dir"
    echo "another file" > "$FIXTURES_DIR/sample_dir/nested_file.txt"
}

# Cleanup test fixtures
cleanup_test_fixtures() {
    rm -rf "$FIXTURES_DIR"
}

# Test file_exists function
test_file_exists() {
    echo "Testing file_exists function..."
    
    # Create a test file
    local test_file="$FIXTURES_DIR/test_file_exists.tmp"
    echo "test" > "$test_file"
    
    if file_exists "$test_file"; then
        echo "✓ file_exists test PASSED - existing file"
    else
        echo "✗ file_exists test FAILED - existing file"
        return 1
    fi
    
    # Test non-existing file
    if ! file_exists "$FIXTURES_DIR/non_existing_file.txt"; then
        echo "✓ file_exists test PASSED - non-existing file"
    else
        echo "✗ file_exists test FAILED - non-existing file"
        return 1
    fi
    
    # Cleanup
    rm -f "$test_file"
    return 0
}

# Test dir_exists function
test_dir_exists() {
    echo "Testing dir_exists function..."
    
    # Create a test directory
    local test_dir="$FIXTURES_DIR/test_dir_exists"
    mkdir -p "$test_dir"
    
    if dir_exists "$test_dir"; then
        echo "✓ dir_exists test PASSED - existing directory"
    else
        echo "✗ dir_exists test FAILED - existing directory"
        return 1
    fi
    
    # Test non-existing directory
    if ! dir_exists "$FIXTURES_DIR/non_existing_dir"; then
        echo "✓ dir_exists test PASSED - non-existing directory"
    else
        echo "✗ dir_exists test FAILED - non-existing directory"
        return 1
    fi
    
    # Cleanup
    rmdir "$test_dir"
    return 0
}

# Test create_dir function
test_create_dir() {
    echo "Testing create_dir function..."
    
    local test_dir="$FIXTURES_DIR/test_create_dir/new/sub/dir"
    
    if create_dir "$test_dir"; then
        if [[ -d "$test_dir" ]]; then
            echo "✓ create_dir test PASSED - directory created"
        else
            echo "✗ create_dir test FAILED - directory not created"
            return 1
        fi
    else
        echo "✗ create_dir test FAILED - function returned error"
        return 1
    fi
    
    # Try to create already existing directory
    if create_dir "$test_dir"; then
        echo "✓ create_dir test PASSED - existing directory handled gracefully"
    else
        echo "✗ create_dir test FAILED - existing directory caused error"
        return 1
    fi
    
    # Cleanup
    rm -rf "$FIXTURES_DIR/test_create_dir"
    return 0
}

# Test copy_with_backup function
test_copy_with_backup() {
    echo "Testing copy_with_backup function..."
    
    local src_file="$FIXTURES_DIR/src_file.txt"
    local dest_file="$FIXTURES_DIR/dest_file.txt"
    
    echo "source content" > "$src_file"
    
    # Copy to new destination
    if copy_with_backup "$src_file" "$dest_file"; then
        if [[ -f "$dest_file" ]] && [[ "$(cat "$dest_file")" == "source content" ]]; then
            echo "✓ copy_with_backup test PASSED - new file copied"
        else
            echo "✗ copy_with_backup test FAILED - new file not copied correctly"
            return 1
        fi
    else
        echo "✗ copy_with_backup test FAILED - copying to new destination failed"
        return 1
    fi
    
    # Modify source and copy again to existing destination
    echo "updated content" > "$src_file"
    if copy_with_backup "$src_file" "$dest_file"; then
        if [[ -f "$dest_file.backup" ]] && [[ -f "$dest_file" ]]; then
            if [[ "$(cat "$dest_file.backup")" == "source content" ]] && [[ "$(cat "$dest_file")" == "updated content" ]]; then
                echo "✓ copy_with_backup test PASSED - backup created when destination exists"
            else
                echo "✗ copy_with_backup test FAILED - backup or new file incorrect"
                return 1
            fi
        else
            echo "✗ copy_with_backup test FAILED - backup not created when needed"
            return 1
        fi
    else
        echo "✗ copy_with_backup test FAILED - copying to existing destination failed"
        return 1
    fi
    
    # Cleanup
    rm -f "$src_file" "$dest_file" "$dest_file.backup"
    return 0
}

# Test file_size function
test_file_size() {
    echo "Testing file_size function..."
    
    local test_file="$FIXTURES_DIR/test_file_size.txt"
    local content="1234567890"  # 10 characters
    
    echo -n "$content" > "$test_file"
    
    local size=$(file_size "$test_file")
    if [[ "$size" == "10" ]]; then
        echo "✓ file_size test PASSED - correct size returned"
    else
        echo "✗ file_size test FAILED - incorrect size returned ($size)"
        return 1
    fi
    
    # Test with non-existing file
    local non_exist_size=$(file_size "$FIXTURES_DIR/non_existing.txt")
    if [[ "$non_exist_size" == "0" ]]; then
        echo "✓ file_size test PASSED - zero size for non-existing file"
    else
        echo "✗ file_size test FAILED - non-zero size for non-existing file"
        return 1
    fi
    
    # Cleanup
    rm -f "$test_file"
    return 0
}

# Run all tests
echo "Running file utilities tests..."
echo ""

setup_test_fixtures

test_file_exists
test_dir_exists
test_create_dir
test_copy_with_backup
test_file_size

cleanup_test_fixtures

echo ""
echo "File utilities tests completed!"