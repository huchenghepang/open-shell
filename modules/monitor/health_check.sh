#!/bin/bash
# health_check.sh - System health monitoring module for Open-Shell

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$(dirname "$(dirname "$(dirname "$SCRIPT_DIR")")")/lib"

# Source required libraries
source "$LIB_DIR/logging.sh"
source "$LIB_DIR/system.sh"
source "$LIB_DIR/network.sh"

# Perform a comprehensive health check
perform_health_check() {
    local report_file="${1:-/tmp/health_report_$(date +%Y%m%d_%H%M%S).txt}"
    local critical_threshold="${2:-90}"  # Percentage for critical alerts
    local warning_threshold="${3:-80}"   # Percentage for warning alerts
    
    log_info "Starting system health check..."
    
    # Initialize report
    {
        echo "System Health Report - $(date)"
        echo "====================================="
    } > "$report_file"
    
    # Check disk usage
    local root_usage=$(get_disk_usage /)
    local status="OK"
    if (( $(echo "$root_usage > $critical_threshold" | bc -l) )); then
        status="CRITICAL"
        log_error "Disk usage is CRITICAL: ${root_usage}%"
    elif (( $(echo "$root_usage > $warning_threshold" | bc -l) )); then
        status="WARNING"
        log_warning "Disk usage is WARNING: ${root_usage}%"
    else
        log_info "Disk usage is OK: ${root_usage}%"
    fi
    echo "Disk Usage (/): ${root_usage}% [$status]" >> "$report_file"
    
    # Check memory usage
    local mem_usage=$(get_memory_usage)
    local mem_status="OK"
    if (( $(echo "$mem_usage > $critical_threshold" | bc -l) )); then
        mem_status="CRITICAL"
        log_error "Memory usage is CRITICAL: ${mem_usage}%"
    elif (( $(echo "$mem_usage > $warning_threshold" | bc -l) )); then
        mem_status="WARNING"
        log_warning "Memory usage is WARNING: ${mem_usage}%"
    else
        log_info "Memory usage is OK: ${mem_usage}%"
    fi
    echo "Memory Usage: ${mem_usage}% [$mem_status]" >> "$report_file"
    
    # Check system load
    local load_avg=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}')
    local load_status="OK"
    if (( $(echo "$load_avg > 4" | bc -l) )); then
        load_status="CRITICAL"
        log_error "System load is CRITICAL: ${load_avg}"
    elif (( $(echo "$load_avg > 2" | bc -l) )); then
        load_status="WARNING"
        log_warning "System load is WARNING: ${load_avg}"
    else
        log_info "System load is OK: ${load_avg}"
    fi
    echo "System Load: ${load_avg} [$load_status]" >> "$report_file"
    
    # Check common services
    local services=("ssh" "cron" "rsyslog")
    local service_report=""
    for service in "${services[@]}"; do
        if service_active "$service"; then
            service_report+="\nService $service: ACTIVE [OK]"
            log_info "Service $service is ACTIVE"
        else
            service_report+="\nService $service: INACTIVE [WARNING]"
            log_warning "Service $service is INACTIVE"
        fi
    done
    echo -e "Services Status:$service_report" >> "$report_file"
    
    # Check network connectivity
    local connectivity_report=""
    local hosts=("google.com" "github.com")
    for host in "${hosts[@]}"; do
        if ping_host "$host"; then
            connectivity_report+="\nConnectivity to $host: REACHABLE [OK]"
            log_info "Connectivity to $host: REACHABLE"
        else
            connectivity_report+="\nConnectivity to $host: UNREACHABLE [WARNING]"
            log_warning "Connectivity to $host: UNREACHABLE"
        fi
    done
    echo -e "Network Connectivity:$connectivity_report" >> "$report_file"
    
    echo "" >> "$report_file"
    echo "Health check completed. Report saved to: $report_file"
    log_info "Health check completed. Report saved to: $report_file"
    
    return 0
}

# Monitor specific service
monitor_service() {
    local service_name="$1"
    
    if service_active "$service_name"; then
        log_info "Service $service_name is running"
        return 0
    else
        log_error "Service $service_name is not running"
        return 1
    fi
}

# Monitor specific port
monitor_port() {
    local host="$1"
    local port="$2"
    
    if port_open "$host" "$port"; then
        log_info "Port $port on $host is open"
        return 0
    else
        log_error "Port $port on $host is closed"
        return 1
    fi
}