# Open-Shell 项目各 Shell 脚本功能详解

## bin/ 目录 - 可执行脚本

### setup.sh

主要入口点脚本，提供 Open-Shell 库的核心命令行接口。

- **功能**: 显示帮助信息、版本信息、系统信息以及运行基本功能测试
- **主要命令**:
  - `help`: 显示帮助信息
  - `version`: 显示版本信息
  - `info`: 显示系统信息
  - `test`: 运行基本功能测试
- **依赖**: logging.sh, system.sh

### utils.sh

实用工具函数入口脚本，提供常用的系统管理功能。

- **功能**: 显示磁盘使用情况、查找最大目录、检查网络连通性
- **主要功能**:
  - `show_disk_usage`: 显示常用目录的磁盘使用情况
  - `show_largest_dirs [path]`: 显示指定路径中最大的10个目录
  - `check_connectivity`: 检查到常用主机的连通性
- **依赖**: logging.sh, file_utils.sh, network.sh

## lib/ 目录 - 核心库文件

### logging.sh

日志记录功能库，提供不同级别的日志记录函数。

- **功能**: 提供信息、错误、警告和调试级别的日志记录
- **主要函数**:
  - `log_info(message)`: 记录信息级别日志
  - `log_error(message)`: 记录错误级别日志到标准错误输出
  - `log_warning(message)`: 记录警告级别日志
  - `log_debug(message)`: 记录调试级别日志（仅当DEBUG设置时）
- **用途**: 为其他脚本提供统一的日志记录接口

### file_utils.sh

文件操作功能库，提供常见的文件和目录操作函数。

- **功能**: 提供文件存在性检查、目录操作、文件复制等功能
- **主要函数**:
  - `file_exists(filepath)`: 检查文件是否存在且可读
  - `dir_exists(dirpath)`: 检查目录是否存在且可写
  - `create_dir(dirpath)`: 创建目录及父目录
  - `copy_with_backup(src, dest)`: 复制文件并备份原文件
  - `safe_remove(filepath)`: 安全删除文件
  - `file_size(filepath)`: 获取文件大小（字节）
- **用途**: 为其他脚本提供文件系统操作的基础功能

### network.sh

网络相关功能库，提供网络连接和通信相关的函数。

- **功能**: 提供主机连通性检查、端口检测、文件下载等功能
- **主要函数**:
  - `ping_host(host, count)`: 检查主机是否可达
  - `port_open(host, port)`: 检查主机上的端口是否开放
  - `download_file(url, destination)`: 使用curl或wget下载文件
  - `get_external_ip()`: 获取外部IP地址
- **用途**: 为其他脚本提供网络操作功能

### system.sh

系统管理功能库，提供系统信息查询和管理相关的函数。

- **功能**: 获取系统信息、检查进程状态、监控资源使用等
- **主要函数**:
  - `get_system_info(type)`: 获取指定类型的系统信息（操作系统、内核、架构、运行时间）
  - `process_running(pid)`: 检查进程是否正在运行
  - `get_memory_usage()`: 获取内存使用百分比
  - `get_disk_usage(path)`: 获取指定路径的磁盘使用百分比
  - `service_active(service)`: 检查服务是否处于活动状态
- **用途**: 为其他脚本提供系统级操作功能

## modules/ 目录 - 功能模块

### modules/backup/backup.sh

备份功能模块，提供文件和目录的备份功能。

- **功能**: 创建文件/目录备份、清理旧备份
- **主要函数**:
  - `create_backup(source_path, backup_dir, timestamp)`: 创建源路径的备份
  - `restore_backup(backup_path, restore_to)`: 从备份恢复
  - `clean_old_backups(backup_dir, keep_count)`: 清理旧备份，保留指定数量
- **依赖**: logging.sh, file_utils.sh
- **用途**: 提供完整的备份解决方案

### modules/backup/restore.sh

备份恢复模块，提供备份管理和恢复功能。

- **功能**: 列出可用备份、查找最新备份、验证备份完整性
- **主要函数**:
  - `list_backups(backup_dir)`: 列出备份目录中的所有备份
  - `find_latest_backup(backup_dir, source_name)`: 查找特定源的最新备份
  - `verify_backup(backup_path)`: 验证备份文件的完整性
- **依赖**: logging.sh, file_utils.sh
- **用途**: 提供备份恢复相关的辅助功能

### modules/deploy/app_deploy.sh

应用部署模块，提供应用程序的部署功能。

- **功能**: 从本地或远程源部署应用程序、回滚部署
- **主要函数**:
  - `deploy_app(source_path, target_path, user)`: 从源路径部署应用到目标路径
  - `deploy_from_remote(remote_url, target_path)`: 从远程URL部署应用
  - `rollback_deployment(app_path, backup_path)`: 回滚到以前的部署版本
- **依赖**: logging.sh, file_utils.sh, network.sh
- **用途**: 提供完整的应用部署解决方案

### modules/monitor/health_check.sh

系统健康监控模块，提供系统健康状况检查功能。

- **功能**: 执行综合健康检查、监控服务和端口、生成健康报告
- **主要函数**:
  - `perform_health_check(report_file, critical_threshold, warning_threshold)`: 执行综合健康检查
  - `monitor_service(service_name)`: 监控特定服务的状态
  - `monitor_port(host, port)`: 监控特定主机和端口
- **依赖**: logging.sh, system.sh, network.sh
- **用途**: 提供系统监控和健康检查功能

## 总结

Open-Shell 是一个模块化设计的 Shell 库，具有清晰的关注点分离。每个模块都有特定的功能领域，便于维护和扩展。bin/ 目录提供用户可直接调用的命令行工具，lib/ 目录提供基础功能库，modules/ 目录提供高级功能模块，形成了一个完整的功能生态系统。
