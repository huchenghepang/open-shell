# API Documentation for Open-Shell

## Library Functions

### Logging Functions (`lib/logging.sh`)

#### `log_info(message)`
Log an informational message with timestamp.

Parameters:
- `message`: The message to log

Example:
```bash
log_info "Application started"
```

#### `log_error(message)`
Log an error message with timestamp to stderr.

Parameters:
- `message`: The error message to log

Example:
```bash
log_error "Failed to connect to database"
```

#### `log_warning(message)`
Log a warning message with timestamp.

Parameters:
- `message`: The warning message to log

Example:
```bash
log_warning "Low disk space detected"
```

#### `log_debug(message)`
Log a debug message with timestamp (only if DEBUG is set).

Parameters:
- `message`: The debug message to log

Example:
```bash
export DEBUG=1
log_debug "Variable value: $var"
```

### File Utilities (`lib/file_utils.sh`)

#### `file_exists(filepath)`
Check if a file exists and is readable.

Parameters:
- `filepath`: Path to the file to check

Returns:
- 0 if file exists and is readable, 1 otherwise

Example:
```bash
if file_exists "/path/to/file.txt"; then
    echo "File exists"
fi
```

#### `dir_exists(dirpath)`
Check if a directory exists and is writable.

Parameters:
- `dirpath`: Path to the directory to check

Returns:
- 0 if directory exists and is writable, 1 otherwise

Example:
```bash
if dir_exists "/path/to/dir"; then
    echo "Directory exists and is writable"
fi
```

#### `create_dir(dirpath)`
Create a directory and parent directories if needed.

Parameters:
- `dirpath`: Path to the directory to create

Returns:
- 0 on success, 1 on failure

Example:
```bash
create_dir "/path/to/new/dir"
```

#### `copy_with_backup(src, dest)`
Copy file with backup of original.

Parameters:
- `src`: Source file path
- `dest`: Destination file path

Returns:
- 0 on success, 1 on failure

Example:
```bash
copy_with_backup "/path/to/original.txt" "/path/to/copy.txt"
```

#### `file_size(filepath)`
Get file size in bytes.

Parameters:
- `filepath`: Path to the file

Returns:
- Size in bytes or 0 if file doesn't exist

Example:
```bash
size=$(file_size "/path/to/file.txt")
echo "File size: $size bytes"
```

### Network Functions (`lib/network.sh`)

#### `ping_host(host, count)`
Check if host is reachable.

Parameters:
- `host`: Host to ping
- `count`: Number of pings to send (default: 1)

Returns:
- 0 if reachable, 1 if not

Example:
```bash
if ping_host "google.com" 3; then
    echo "Host is reachable"
fi
```

#### `port_open(host, port)`
Check if port is open on host.

Parameters:
- `host`: Host to check
- `port`: Port to check

Returns:
- 0 if port is open, 1 if closed

Example:
```bash
if port_open "localhost" 80; then
    echo "Port 80 is open"
fi
```

### System Functions (`lib/system.sh`)

#### `get_system_info(type)`
Get system information of specified type.

Parameters:
- `type`: Type of information (os, kernel, arch, uptime)

Returns:
- System information string

Example:
```bash
os_info=$(get_system_info "os")
echo "Operating System: $os_info"
```