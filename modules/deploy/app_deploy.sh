#!/bin/bash
# app_deploy.sh - Application deployment module for Open-Shell

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$(dirname "$(dirname "$(dirname "$SCRIPT_DIR")")")/lib"

# Source required libraries
source "$LIB_DIR/logging.sh"
source "$LIB_DIR/file_utils.sh"
source "$LIB_DIR/network.sh"

# Deploy an application from source
deploy_app() {
    local source_path="$1"
    local target_path="$2"
    local user="${3:-$(whoami)}"
    
    if [[ ! -e "$source_path" ]]; then
        log_error "Source path does not exist: $source_path"
        return 1
    fi
    
    # Create target directory
    if ! create_dir "$target_path"; then
        log_error "Could not create target directory: $target_path"
        return 1
    fi
    
    log_info "Starting deployment from $source_path to $target_path"
    
    # Perform the deployment based on source type
    if [[ -d "$source_path" ]]; then
        rsync -av --exclude='.git' "$source_path/" "$target_path/"
    else
        cp "$source_path" "$target_path/"
    fi
    
    # Change ownership if needed
    if [[ "$user" != "$(whoami)" ]] && command -v sudo >/dev/null 2>&1; then
        sudo chown -R "$user:$user" "$target_path"
    fi
    
    log_info "Deployment completed successfully to $target_path"
    return 0
}

# Deploy from remote source
deploy_from_remote() {
    local remote_url="$1"
    local target_path="$2"
    local temp_dir="/tmp/open_shell_deploy_$$"
    
    # Create temporary directory
    if ! create_dir "$temp_dir"; then
        log_error "Could not create temporary directory: $temp_dir"
        return 1
    fi
    
    log_info "Downloading from $remote_url"
    
    # Download the source
    if [[ "$remote_url" =~ ^https?:// ]]; then
        local filename=$(basename "$remote_url")
        local local_file="$temp_dir/$filename"
        
        if download_file "$remote_url" "$local_file"; then
            log_info "Downloaded $remote_url to $local_file"
            
            # Extract if it's an archive
            if [[ "$filename" == *.tar.gz || "$filename" == *.tgz ]]; then
                create_dir "$target_path"
                tar -xzf "$local_file" -C "$target_path" --strip-components=1
                log_info "Extracted to $target_path"
            else
                # Just copy the file
                create_dir "$(dirname "$target_path")"
                cp "$local_file" "$target_path"
                log_info "Copied to $target_path"
            fi
            
            # Cleanup
            rm -rf "$temp_dir"
            return 0
        else
            log_error "Failed to download from $remote_url"
            rm -rf "$temp_dir"
            return 1
        fi
    else
        log_error "Unsupported remote URL format: $remote_url"
        rm -rf "$temp_dir"
        return 1
    fi
}

# Rollback deployment to previous version
rollback_deployment() {
    local app_path="$1"
    local backup_path="${2:-${app_path}.backup}"
    
    if [[ ! -e "$backup_path" ]]; then
        log_error "Backup path does not exist: $backup_path"
        return 1
    fi
    
    log_info "Rolling back deployment from $backup_path to $app_path"
    
    # Remove current deployment
    if [[ -d "$app_path" ]]; then
        rm -rf "$app_path"
    elif [[ -f "$app_path" ]]; then
        rm "$app_path"
    fi
    
    # Restore from backup
    if [[ -d "$backup_path" ]]; then
        mv "$backup_path" "$app_path"
    else
        create_dir "$(dirname "$app_path")"
        mv "$backup_path" "$app_path"
    fi
    
    log_info "Rollback completed successfully"
    return 0
}