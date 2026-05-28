#!/bin/bash
# backup.sh - Backup functionality module for Open-Shell

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$(dirname "$(dirname "$SCRIPT_DIR")")/lib"

# Source required libraries
source "$LIB_DIR/logging.sh"
source "$LIB_DIR/file_utils.sh"

# Create a backup of a file or directory
create_backup() {
    local source_path="$1"
    local backup_dir="$2"
    local timestamp="${3:-$(date +%Y%m%d_%H%M%S)}"
    
    if [[ ! -e "$source_path" ]]; then
        log_error "Source path does not exist: $source_path"
        return 1
    fi
    
    if ! create_dir "$backup_dir"; then
        log_error "Could not create backup directory: $backup_dir"
        return 1
    fi
    
    local filename=$(basename "$source_path")
    local backup_path="$backup_dir/${filename}_backup_$timestamp"
    
    if [[ -d "$source_path" ]]; then
        tar -czf "$backup_path.tar.gz" -C "$(dirname "$source_path")" "$(basename "$source_path")"
        log_info "Directory backup created: $backup_path.tar.gz"
    else
        cp "$source_path" "$backup_path"
        log_info "File backup created: $backup_path"
    fi
    
    return 0
}

# Restore from backup
restore_backup() {
    local backup_path="$1"
    local restore_to="$2"
    
    if [[ ! -e "$backup_path" ]]; then
        log_error "Backup file does not exist: $backup_path"
        return 1
    fi
    
    if [[ -z "$restore_to" ]]; then
        log_error "Restore destination not specified"
        return 1
    fi
    
    if [[ "$backup_path" == *.tar.gz ]]; then
        mkdir -p "$restore_to"
        tar -xzf "$backup_path" -C "$restore_to"
        log_info "Archive restored to: $restore_to"
    else
        cp "$backup_path" "$restore_to/"
        log_info "File restored to: $restore_to/$(basename "$backup_path")"
    fi
    
    return 0
}

# Clean old backups (keep only last N)
clean_old_backups() {
    local backup_dir="$1"
    local keep_count="${2:-5}"
    
    if [[ ! -d "$backup_dir" ]]; then
        log_error "Backup directory does not exist: $backup_dir"
        return 1
    fi
    
    # Find all backup files, sort by modification time (newest first), skip the first N, and remove them
    find "$backup_dir" -type f -name "*backup_*" -printf '%T@ %p\n' | \
        sort -k 1nr | \
        tail -n +$((keep_count + 1)) | \
        cut -d ' ' -f 2- | \
        while read -r file; do
            rm "$file"
            log_info "Removed old backup: $file"
        done
    
    return 0
}