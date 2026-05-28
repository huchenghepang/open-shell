# Open-Shell 库

一个全面、模块化的 Shell 库，专为在各种 Shell 脚本场景中轻松集成和使用而设计。

## 安装

```bash
git clone https://github.com/huchenghepang/open-shell.git
cd open-shell
make install
```

## 使用方法

```bash
source lib/logging.sh
log_info "Hello World"
```

## 功能特点

- 模块化设计，关注点分离明确
- 全面的实用函数
- 易于扩展和维护
- 文档完善的 API
- 多语言配置支持 (英文/中文)

## 配置

该库支持多种配置语言：

- 英文配置: `config/default.conf`, `config/config.json`, `config/settings.env`
- 中文配置: `config/default_zh.conf`, `config/config_zh.json`, `config/settings_zh.env`

## 文档

完整的双语文档：

- 英文文档: `docs/API.md`, `docs/CONTRIBUTING.md`, `docs/SHELL_FUNCTIONS.md`
- 中文文档: `docs/API_zh.md`, `docs/CONTRIBUTING_zh.md`, `docs/SHELL_FUNCTIONS_zh.md`
