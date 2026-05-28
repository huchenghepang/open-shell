#!/bin/bash
# build.sh - Build script for Open-Shell

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_step() {
    echo -e "${BLUE}>>> $1${NC}"
}

print_success() {
    echo -e "${GREEN}=== $1 ===${NC}"
}

print_warning() {
    echo -e "${YELLOW}*** $1 ***${NC}"
}

print_error() {
    echo -e "${RED}!!! $1 !!!${NC}"
}

print_info() {
    echo "$1"
}

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Configuration
BUILD_DIR="$PROJECT_ROOT/build"
DIST_DIR="$PROJECT_ROOT/dist"
PACKAGE_NAME="open-shell-$(date +%Y%m%d_%H%M%S)"

# Create build environment
setup_build_env() {
    print_step "Setting up build environment..."
    
    # Create build directories
    mkdir -p "$BUILD_DIR" "$DIST_DIR"
    
    print_info "Build directory: $BUILD_DIR"
    print_info "Distribution directory: $DIST_DIR"
}

# Run tests
run_tests() {
    print_step "Running tests..."
    
    local test_failed=0
    
    # Find and run all test files
    for test_script in "$PROJECT_ROOT"/tests/test_*.sh; do
        if [[ -f "$test_script" ]]; then
            print_info "Running $(basename "$test_script")..."
            if bash "$test_script"; then
                print_info "✓ $(basename "$test_script") PASSED"
            else
                print_error "✗ $(basename "$test_script") FAILED"
                test_failed=1
            fi
        fi
    done
    
    if [[ $test_failed -eq 1 ]]; then
        print_error "Some tests failed. Please fix them before building."
        exit 1
    else
        print_success "All tests passed!"
    fi
}

# Generate documentation
generate_docs() {
    print_step "Generating documentation..."
    
    # Create a combined documentation file
    local doc_file="$BUILD_DIR/documentation.txt"
    
    echo "# Open-Shell Documentation" > "$doc_file"
    echo "" >> "$doc_file"
    echo "Generated on: $(date)" >> "$doc_file"
    echo "" >> "$doc_file"
    
    # Add README content
    echo "## Project Overview" >> "$doc_file"
    cat "$PROJECT_ROOT/README.md" >> "$doc_file"
    echo "" >> "$doc_file"
    
    # Add API documentation
    echo "## API Documentation" >> "$doc_file"
    cat "$PROJECT_ROOT/docs/API.md" >> "$doc_file"
    echo "" >> "$doc_file"
    
    print_info "Documentation generated: $doc_file"
}

# Create distribution package
create_package() {
    print_step "Creating distribution package..."
    
    local temp_dir="$BUILD_DIR/$PACKAGE_NAME"
    mkdir -p "$temp_dir"
    
    # Copy all project files except build artifacts
    rsync -av \
        --exclude='build/' \
        --exclude='dist/' \
        --exclude='.git/' \
        --exclude='*.swp' \
        --exclude='*~' \
        "$PROJECT_ROOT/" "$temp_dir/"
    
    # Create tarball
    local tar_file="$DIST_DIR/${PACKAGE_NAME}.tar.gz"
    tar -czf "$tar_file" -C "$BUILD_DIR" "$(basename "$temp_dir")"
    
    print_success "Package created: $tar_file"
    print_info "Package size: $(du -h "$tar_file" | cut -f1)"
}

# Run static analysis
static_analysis() {
    print_step "Performing static analysis..."
    
    local issues_found=0
    
    # Check for common shell scripting issues
    if command -v shellcheck >/dev/null 2>&1; then
        print_info "Running shellcheck..."
        for script in "$PROJECT_ROOT"/{bin,lib,modules,scripts,tests}/**/*.sh "$PROJECT_ROOT"/{bin,lib,modules,scripts,tests}/*.sh; do
            if [[ -f "$script" ]]; then
                if ! shellcheck "$script"; then
                    issues_found=1
                fi
            fi
        done
    else
        print_warning "shellcheck not found. Install it for better static analysis: 'sudo apt-get install shellcheck'"
    fi
    
    if [[ $issues_found -eq 0 ]]; then
        print_success "Static analysis completed without issues!"
    else
        print_warning "Static analysis found potential issues."
    fi
}

# Show build summary
show_summary() {
    print_success "Build completed successfully!"
    echo
    print_info "Build directory: $BUILD_DIR"
    print_info "Distribution packages:"
    ls -lh "$DIST_DIR/"*
    echo
    print_info "Build artifacts preserved in: $BUILD_DIR"
    print_success "Ready for distribution!"
}

# Clean build artifacts
clean_build() {
    print_step "Cleaning build artifacts..."
    
    if [[ -d "$BUILD_DIR" ]]; then
        rm -rf "$BUILD_DIR"
        print_info "Build directory removed: $BUILD_DIR"
    fi
    
    if [[ -d "$DIST_DIR" ]]; then
        rm -rf "$DIST_DIR"
        print_info "Distribution directory removed: $DIST_DIR"
    fi
    
    print_success "Build cleaned!"
}

# Parse command line arguments
case "${1:-build}" in
    "build")
        setup_build_env
        run_tests
        static_analysis
        generate_docs
        create_package
        show_summary
        ;;
    "test")
        run_tests
        ;;
    "docs")
        setup_build_env
        generate_docs
        ;;
    "package")
        setup_build_env
        create_package
        ;;
    "analyze")
        static_analysis
        ;;
    "clean")
        clean_build
        ;;
    *)
        print_error "Usage: $0 [build|test|docs|package|analyze|clean]"
        echo "  build   - Full build process (default)"
        echo "  test    - Run tests only"
        echo "  docs    - Generate documentation only"
        echo "  package - Create distribution package only"
        echo "  analyze - Static analysis only"
        echo "  clean   - Remove build artifacts"
        exit 1
        ;;
esac