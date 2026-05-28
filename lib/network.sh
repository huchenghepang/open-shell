#!/bin/bash
# network.sh - Network-related functions for Open-Shell

# Check if host is reachable
ping_host() {
    local host="$1"
    local count="${2:-1}"
    
    ping -c "$count" -W 5 "$host" >/dev/null 2>&1
    return $?
}

# Check if port is open on host
port_open() {
    local host="$1"
    local port="$2"
    
    timeout 5 bash -c "</dev/tcp/$host/$port" 2>/dev/null
    return $?
}

# Download file using curl or wget
download_file() {
    local url="$1"
    local destination="$2"
    
    if command -v curl >/dev/null 2>&1; then
        curl -L -o "$destination" "$url"
        return $?
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$destination" "$url"
        return $?
    else
        echo "Neither curl nor wget found" >&2
        return 1
    fi
}

# Get external IP address
get_external_ip() {
    if command -v curl >/dev/null 2>&1; then
        curl -s https://api.ipify.org
    elif command -v wget >/dev/null 2>&1; then
        wget -qO- https://api.ipify.org
    else
        echo "Neither curl nor wget found" >&2
        return 1
    fi
}