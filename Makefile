# Makefile for Open-Shell

# Default target
.PHONY: all
all: help

# Help target
.PHONY: help
help:
	@echo "Open-Shell Makefile targets:"
	@echo ""
	@echo "  install     - Install Open-Shell to system"
	@echo "  uninstall   - Uninstall Open-Shell from system"
	@echo "  test        - Run all tests"
	@echo "  build       - Build distribution package"
	@echo "  clean       - Clean build artifacts"
	@echo "  docs        - Generate documentation"
	@echo "  analyze     - Run static analysis"
	@echo "  dist        - Create distribution package"
	@echo "  check       - Run tests and static analysis"
	@echo "  help        - Show this help message"
	@echo ""

# Install target
.PHONY: install
install:
	bash scripts/install.sh install

# Uninstall target
.PHONY: uninstall
uninstall:
	bash scripts/install.sh uninstall

# Test target
.PHONY: test
test:
	bash scripts/build.sh test

# Build target
.PHONY: build
build:
	bash scripts/build.sh build

# Clean target
.PHONY: clean
clean:
	bash scripts/build.sh clean

# Documentation target
.PHONY: docs
docs:
	bash scripts/build.sh docs

# Static analysis target
.PHONY: analyze
analyze:
	bash scripts/build.sh analyze

# Distribution target
.PHONY: dist
dist:
	bash scripts/build.sh package

# Check target (tests + analysis)
.PHONY: check
check:
	bash scripts/build.sh test
	bash scripts/build.sh analyze

# Development setup
.PHONY: dev-setup
dev-setup:
	@echo "Setting up development environment..."
	@mkdir -p tmp
	@echo "Development environment ready."

# Run a quick test
.PHONY: quick-test
quick-test:
	@echo "Running quick functionality test..."
	bin/setup.sh version
	bin/setup.sh info
	@echo "Quick test completed."