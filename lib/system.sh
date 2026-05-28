#!/bin/bash
# system.sh - System management functions for Open-Shell

# Get system information
get_system_info() {
    local info_type="$1"
    
    case "$info_type" in
        "os")
            if [[ -f /etc/os-release ]]; then
                . /etc/os-release
                echo "$NAME $VERSION_ID"
            else
                uname -s
            fi
            ;;
        "kernel")
            uname -r
            ;;
        "arch")
            uname -m
            ;;
        "uptime")
            uptime -p 2>/dev/null || cat /proc/uptime | awk '{print $1/60/60/24 " days"}'
            ;;
        *)
            echo "Unknown info type: $info_type"
            return 1
            ;;
    esac
}

# Check if process is running
process_running() {
    local pid="$1"
    
    kill -0 "$pid" 2>/dev/null
    return $?
}

# Get memory usage percentage
get_memory_usage() {
    free | grep Mem | awk '{printf("%.2f"), $3/$2 * 100.0}'
}

# Get disk usage percentage for a path
get_disk_usage() {
    local path="${1:-/}"
    df "$path" | awk 'NR==2 {print $5}' | sed 's/%//'
}

# Check if service is active (works on systemd systems)
service_active() {
    local service="$1"
    
    if command -v systemctl >/dev/null 2>&1; then
        systemctl is-active --quiet "$service"
        return $?
    else
        # Fallback for older systems
        service "$service" status 2>/dev/null | grep -q running
        return $?
    fi
}