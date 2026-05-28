# Open-Shell API 文档

## 库函数

### 日志函数 (`lib/logging.sh`)

#### `log_info(message)`
使用时间戳记录信息消息。

参数:
- `message`: 要记录的消息

示例:
```bash
log_info "应用程序已启动"
```

#### `log_error(message)`
使用时间戳将错误消息记录到标准错误输出。

参数:
- `message`: 要记录的错误消息

示例:
```bash
log_error "连接数据库失败"
```

#### `log_warning(message)`
使用时间戳记录警告消息。

参数:
- `message`: 要记录的警告消息

示例:
```bash
log_warning "检测到磁盘空间不足"
```

#### `log_debug(message)`
使用时间戳记录调试消息 (仅当设置了 DEBUG 时)。

参数:
- `message`: 要记录的调试消息

示例:
```bash
export DEBUG=1
log_debug "变量值: $var"
```

### 文件工具 (`lib/file_utils.sh`)

#### `file_exists(filepath)`
检查文件是否存在且可读。

参数:
- `filepath`: 要检查的文件路径

返回值:
- 如果文件存在且可读则返回 0，否则返回 1

示例:
```bash
if file_exists "/path/to/file.txt"; then
    echo "文件存在"
fi
```

#### `dir_exists(dirpath)`
检查目录是否存在且可写。

参数:
- `dirpath`: 要检查的目录路径

返回值:
- 如果目录存在且可写则返回 0，否则返回 1

示例:
```bash
if dir_exists "/path/to/dir"; then
    echo "目录存在且可写"
fi
```

#### `create_dir(dirpath)`
创建目录，如果需要则同时创建父目录。

参数:
- `dirpath`: 要创建的目录路径

返回值:
- 成功时返回 0，失败时返回 1

示例:
```bash
create_dir "/path/to/new/dir"
```

#### `copy_with_backup(src, dest)`
复制文件并备份原文件。

参数:
- `src`: 源文件路径
- `dest`: 目标文件路径

返回值:
- 成功时返回 0，失败时返回 1

示例:
```bash
copy_with_backup "/path/to/original.txt" "/path/to/copy.txt"
```

#### `file_size(filepath)`
获取文件大小（以字节为单位）。

参数:
- `filepath`: 文件路径

返回值:
- 以字节为单位的大小，如果文件不存在则返回 0

示例:
```bash
size=$(file_size "/path/to/file.txt")
echo "文件大小: $size 字节"
```

### 网络函数 (`lib/network.sh`)

#### `ping_host(host, count)`
检查主机是否可达。

参数:
- `host`: 要 ping 的主机
- `count`: 要发送的 ping 次数 (默认: 1)

返回值:
- 如果可达则返回 0，否则返回 1

示例:
```bash
if ping_host "google.com" 3; then
    echo "主机可达"
fi
```

#### `port_open(host, port)`
检查主机上的端口是否开放。

参数:
- `host`: 要检查的主机
- `port`: 要检查的端口

返回值:
- 如果端口开放则返回 0，如果关闭则返回 1

示例:
```bash
if port_open "localhost" 80; then
    echo "端口 80 已开放"
fi
```

### 系统函数 (`lib/system.sh`)

#### `get_system_info(type)`
获取指定类型的系统信息。

参数:
- `type`: 信息类型 (os, kernel, arch, uptime)

返回值:
- 系统信息字符串

示例:
```bash
os_info=$(get_system_info "os")
echo "操作系统: $os_info"
```