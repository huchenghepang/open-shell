#!/bin/bash
# file_utils.sh - File manipulation functions for Open-Shell

# Check if a file exists and is readable
file_exists() {
    [[ -f "$1" && -r "$1" ]]
}

# Check if a directory exists and is writable
dir_exists() {
    [[ -d "$1" && -w "$1" ]]
}

# Create a directory and parent directories if needed
create_dir() {
    if [[ ! -d "$1" ]]; then
        mkdir -p "$1"
        return $?
    fi
    return 0
}

# Copy file with backup of original
copy_with_backup() {
    local src="$1"
    local dest="$2"
    
    if [[ -f "$dest" ]]; then
        cp "$dest" "$dest.backup"
    fi
    
    cp "$src" "$dest"
    return $?
}

# Remove file if it exists
safe_remove() {
    if [[ -f "$1" ]]; then
        rm "$1"
        return $?
    fi
    return 0
}

# Get file size in bytes
file_size() {
    if [[ -f "$1" ]]; then
        stat -c%s "$1"
    else
        echo 0
    fi
}