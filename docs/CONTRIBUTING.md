# Contributing to Open-Shell

We welcome contributions to Open-Shell! This document outlines the guidelines for contributing to the project.

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/yourusername/open-shell.git`
3. Create a new branch: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Test your changes thoroughly
6. Commit your changes: `git commit -m "Add your descriptive commit message"`
7. Push to your fork: `git push origin feature/your-feature-name`
8. Submit a pull request

## Code Standards

### Shell Scripting Best Practices

1. Use bash 4.x features if needed, but indicate compatibility requirements
2. Include proper shebang: `#!/bin/bash`
3. Use `set -euo pipefail` at the beginning of executable scripts for error handling
4. Use consistent naming conventions:
   - Functions: lowercase with underscores (e.g., `my_function_name`)
   - Variables: UPPERCASE for global constants, lowercase for local vars
   - Files: lowercase with underscores (e.g., `utility_functions.sh`)

5. Quote variables to prevent word splitting and pathname expansion
6. Use `[[ ]]` instead of `[ ]` for conditionals
7. Include helpful comments for complex logic

### Directory Structure

Maintain the established directory structure:
```
├── bin/              # Executable scripts
├── lib/              # Library functions
├── modules/          # Feature modules
│   ├── backup/
│   ├── deploy/
│   └── monitor/
├── config/           # Configuration files
├── tests/            # Test scripts
└── docs/             # Documentation
```

## Adding New Features

1. Place new functions in appropriate library files in `lib/`
2. Create new modules in the `modules/` directory
3. Add corresponding tests in the `tests/` directory
4. Update documentation in the `docs/` directory
5. Follow the existing code style and patterns

## Testing

1. Write tests for new functionality in the `tests/` directory
2. Ensure all existing tests pass before submitting
3. Test on multiple shell environments if possible

To run tests:
```bash
bash tests/test_logging.sh
bash tests/test_file_utils.sh
```

## Submitting Changes

1. Ensure all tests pass
2. Update documentation as needed
3. Write clear, descriptive commit messages
4. Submit a pull request with a detailed explanation of your changes
5. Reference any related issues in your pull request description

## Reporting Issues

When reporting issues, please include:

1. Detailed steps to reproduce the issue
2. Expected vs actual behavior
3. Your shell version and operating system
4. Any relevant error messages
5. Screenshots if applicable

## Style Guide

### Comments
- Use `#` for single-line comments
- Add comments for complex logic or non-obvious operations
- Document public functions with usage examples

### Error Handling
- Use appropriate exit codes (0 for success, non-zero for failure)
- Provide meaningful error messages
- Handle edge cases appropriately

Thank you for contributing to Open-Shell!