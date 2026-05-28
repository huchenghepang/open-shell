#!/bin/bash
# restore.sh - Backup restoration module for Open-Shell

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$(dirname "$SCRIPT_DIR")"
LIB_DIR="$(dirname "$BACKUP_DIR")/lib"

# Source required libraries
source "$LIB_DIR/logging.sh"
source "$LIB_DIR/file_utils.sh"

# List available backups in a directory
list_backups() {
    local backup_dir="$1"
    
    if [[ ! -d "$backup_dir" ]]; then
        log_error "Backup directory does not exist: $backup_dir"
        return 1
    fi
    
    log_info "Available backups in $backup_dir:"
    find "$backup_dir" -type f -name "*backup_*" -exec ls -t {} + 2>/dev/null | head -20
}

# Find latest backup for a specific source
find_latest_backup() {
    local backup_dir="$1"
    local source_name="$2"
    
    if [[ ! -d "$backup_dir" ]]; then
        log_error "Backup directory does not exist: $backup_dir"
        return 1
    fi
    
    local latest_backup=$(find "$backup_dir" -name "${source_name}*" -name "*backup_*" -type f 2>/dev/null | sort -r | head -n 1)
    
    if [[ -n "$latest_backup" ]]; then
        echo "$latest_backup"
        return 0
    else
        log_error "No backups found for $source_name in $backup_dir"
        return 1
    fi
}

# Verify backup integrity
verify_backup() {
    local backup_path="$1"
    
    if [[ ! -e "$backup_path" ]]; then
        log_error "Backup file does not exist: $backup_path"
        return 1
    fi
    
    if [[ "$backup_path" == *.tar.gz ]]; then
        if tar -tzf "$backup_path" >/dev/null 2>&1; then
            log_info "Backup archive is valid: $backup_path"
            return 0
        else
            log_error "Backup archive is corrupted: $backup_path"
            return 1
        fi
    else
        log_info "Backup file exists and is readable: $backup_path"
        return 0
    fi
}