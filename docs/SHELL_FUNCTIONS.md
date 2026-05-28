# Open-Shell Project Shell Scripts Functionality Overview

## bin/ Directory - Executable Scripts

### setup.sh
Main entry point script that provides the core command-line interface for the Open-Shell library.
- **Function**: Displays help information, version information, system information, and runs basic functionality tests
- **Main Commands**:
  - `help`: Shows help information
  - `version`: Displays version information
  - `info`: Shows system information
  - `test`: Runs basic functionality tests
- **Dependencies**: logging.sh, system.sh

### utils.sh
Utility functions entry point script that provides commonly used system management functions.
- **Function**: Displays disk usage, finds largest directories, checks network connectivity
- **Main Functions**:
  - `show_disk_usage`: Shows disk usage report for common directories
  - `show_largest_dirs [path]`: Shows top 10 largest directories in a specified path
  - `check_connectivity`: Checks connectivity to common hosts
- **Dependencies**: logging.sh, file_utils.sh, network.sh

## lib/ Directory - Core Library Files

### logging.sh
Logging functions library that provides different levels of logging functions.
- **Function**: Provides info, error, warning, and debug level logging
- **Main Functions**:
  - `log_info(message)`: Logs info level message
  - `log_error(message)`: Logs error level message to stderr
  - `log_warning(message)`: Logs warning level message
  - `log_debug(message)`: Logs debug level message (only when DEBUG is set)
- **Usage**: Provides a unified logging interface for other scripts

### file_utils.sh
File manipulation functions library that provides common file and directory operations.
- **Function**: Provides file existence checks, directory operations, file copying, and more
- **Main Functions**:
  - `file_exists(filepath)`: Checks if file exists and is readable
  - `dir_exists(dirpath)`: Checks if directory exists and is writable
  - `create_dir(dirpath)`: Creates directory and parent directories if needed
  - `copy_with_backup(src, dest)`: Copies file with backup of original
  - `safe_remove(filepath)`: Safely removes file
  - `file_size(filepath)`: Gets file size in bytes
- **Usage**: Provides basic filesystem operation functionality for other scripts

### network.sh
Network-related functions library that provides network connection and communication functions.
- **Function**: Provides host connectivity checks, port detection, file downloads, and more
- **Main Functions**:
  - `ping_host(host, count)`: Checks if host is reachable
  - `port_open(host, port)`: Checks if port is open on host
  - `download_file(url, destination)`: Downloads file using curl or wget
  - `get_external_ip()`: Gets external IP address
- **Usage**: Provides network operation functionality for other scripts

### system.sh
System management functions library that provides system information queries and management functions.
- **Function**: Gets system information, checks process status, monitors resource usage, and more
- **Main Functions**:
  - `get_system_info(type)`: Gets system information of specified type (OS, kernel, architecture, uptime)
  - `process_running(pid)`: Checks if process is running
  - `get_memory_usage()`: Gets memory usage percentage
  - `get_disk_usage(path)`: Gets disk usage percentage for a specified path
  - `service_active(service)`: Checks if service is active
- **Usage**: Provides system-level operation functionality for other scripts

## modules/ Directory - Feature Modules

### modules/backup/backup.sh
Backup functionality module that provides file and directory backup functions.
- **Function**: Creates file/directory backups, cleans old backups
- **Main Functions**:
  - `create_backup(source_path, backup_dir, timestamp)`: Creates backup of source path
  - `restore_backup(backup_path, restore_to)`: Restores from backup
  - `clean_old_backups(backup_dir, keep_count)`: Cleans old backups, keeps specified count
- **Dependencies**: logging.sh, file_utils.sh
- **Usage**: Provides complete backup solution

### modules/backup/restore.sh
Backup restoration module that provides backup management and restoration functions.
- **Function**: Lists available backups, finds latest backup, verifies backup integrity
- **Main Functions**:
  - `list_backups(backup_dir)`: Lists all backups in backup directory
  - `find_latest_backup(backup_dir, source_name)`: Finds latest backup for specific source
  - `verify_backup(backup_path)`: Verifies backup file integrity
- **Dependencies**: logging.sh, file_utils.sh
- **Usage**: Provides auxiliary functions for backup restoration

### modules/deploy/app_deploy.sh
Application deployment module that provides application deployment functions.
- **Function**: Deploys applications from local or remote sources, rolls back deployments
- **Main Functions**:
  - `deploy_app(source_path, target_path, user)`: Deploys application from source to target path
  - `deploy_from_remote(remote_url, target_path)`: Deploys application from remote URL
  - `rollback_deployment(app_path, backup_path)`: Rolls back to previous deployment version
- **Dependencies**: logging.sh, file_utils.sh, network.sh
- **Usage**: Provides complete application deployment solution

### modules/monitor/health_check.sh
System health monitoring module that provides system health status checking functions.
- **Function**: Performs comprehensive health checks, monitors services and ports, generates health reports
- **Main Functions**:
  - `perform_health_check(report_file, critical_threshold, warning_threshold)`: Performs comprehensive health check
  - `monitor_service(service_name)`: Monitors status of specific service
  - `monitor_port(host, port)`: Monitors specific host and port
- **Dependencies**: logging.sh, system.sh, network.sh
- **Usage**: Provides system monitoring and health check functions

## Summary
Open-Shell is a modularly designed Shell library with clear separation of concerns. Each module has a specific functional domain, making it easy to maintain and extend. The bin/ directory provides command-line tools that users can call directly, the lib/ directory provides basic functionality libraries, and the modules/ directory provides advanced functionality modules, forming a complete functional ecosystem.