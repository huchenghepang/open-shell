#!/bin/bash
# ============================================
# Git 变更分析器 - 增强版（含脱敏功能）
# 功能：生成暂存区变更报告，支持多种格式输出，自动脱敏敏感信息
# 用法：./git_context.sh [选项]
# ============================================

set -euo pipefail  # 严格模式

# ============================================
# 配置变量
# ============================================
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# 默认配置
MAX_FILE_SIZE=50000          # 最大显示行数
DIFF_CONTEXT=3               # diff 上下文行数
OUTPUT_FORMAT="md"           # markdown|json|text
INCLUDE_FULL_FILES=true      # 是否包含完整文件内容
INTERACTIVE_MODE=false       # 交互模式
SHOW_HELP=false              # 显示帮助
DETECT_SENSITIVE=true        # 检测敏感信息
OUTPUT_FILE=""               # 自定义输出文件名
REDACT_SENSITIVE=true        # 是否脱敏敏感信息
AI_ANALYSIS=false           # 是否启用 AI 分析模式
OUTPUT_DIR="logs/commit"      # 新增：输出目录
OUTPUT_FILE=""               # 自定义输出文件名（相对路径或绝对路径）

# 排除的文件模式
EXCLUDE_PATTERNS=(
    "*.lock"
    "*.log"
    "*.tmp"
    "*.swp"
    "*.bak"
    "node_modules/*"
    "dist/*"
    "build/*"
    ".env*"                    # 排除所有 .env 开头的文件
    "*.min.js"
    "*.min.css"
    "*.key"
    "*.pem"
    "*.crt"
    "*.p12"
)

# 敏感信息模式（用于检测和脱敏）
SENSITIVE_PATTERNS=(
    "password"
    "secret"
    "token"
    "api_key"
    "apikey"
    "private_key"
    "aws_secret"
    "access_key"
    "database_url"
    "jdbc:"
    "mongodb://"
    "redis://"
    "mysql://"
    "postgresql://"
)

# ============================================
# 辅助函数
# ============================================

show_help() {
    cat << EOF
${GREEN}Git 变更分析器 - 增强版（含脱敏功能）${NC}

用法: $0 [选项]

选项:
  -a              显示完整文件内容（不截断）
  -f SIZE         设置文件截断大小（默认 ${MAX_FILE_SIZE} 行）
  -l LINES        设置 diff 上下文行数（默认 ${DIFF_CONTEXT}）
  -o FILE         自定义输出文件名
  -m FORMAT       输出格式: markdown, json, text (默认: markdown)
  -i              交互模式（选择要包含的文件）
  -s              跳过敏感信息检测
  -r              跳过敏感信息脱敏（默认会脱敏）
  -h              显示此帮助信息
  -e             启用 AI 分析模式
示例:
  $0                           # 标准模式（自动脱敏）
  $0 -a -f 100000             # 完整内容，截断 10 万行
  $0 -l 5 -m json             # diff 5 行上下文，JSON 格式
  $0 -i -s                    # 交互模式，跳过敏感检测
  $0 -o report.md             # 输出到指定文件

环境变量:
  GIT_CONTEXT_EXCLUDE   额外排除模式，逗号分隔 (如 "*.test.js,*.spec.js")
  GIT_CONTEXT_SENSITIVE 额外敏感模式，逗号分隔

EOF
}

# 解析命令行参数
parse_args() {
    while getopts "a f: l: o: m: i s r h e" opt; do
        case $opt in
            a) INCLUDE_FULL_FILES=true; MAX_FILE_SIZE=999999 ;;
            f) MAX_FILE_SIZE="$OPTARG" ;;
            l) DIFF_CONTEXT="$OPTARG" ;;
            o) OUTPUT_FILE="$OPTARG" ;;
            m) OUTPUT_FORMAT="$OPTARG" ;;
            i) INTERACTIVE_MODE=true ;;
            s) DETECT_SENSITIVE=false ;;
            r) REDACT_SENSITIVE=false ;;
            h) SHOW_HELP=true ;;
            e) AI_ANALYSIS=true ;;
            *) show_help; exit 1 ;;
        esac
    done
}

# 加载额外的排除模式
load_exclude_patterns() {
    if [ -n "${GIT_CONTEXT_EXCLUDE:-}" ]; then
        IFS=',' read -ra extra <<< "$GIT_CONTEXT_EXCLUDE"
        EXCLUDE_PATTERNS+=("${extra[@]}")
    fi
}

# 加载额外的敏感模式
load_sensitive_patterns() {
    if [ -n "${GIT_CONTEXT_SENSITIVE:-}" ]; then
        IFS=',' read -ra extra <<< "$GIT_CONTEXT_SENSITIVE"
        SENSITIVE_PATTERNS+=("${extra[@]}")
    fi
}

# 检查文件是否应该被排除
should_include_file() {
    local file="$1"
    for pattern in "${EXCLUDE_PATTERNS[@]}"; do
        if [[ "$file" == $pattern ]] || [[ "$file" =~ $pattern ]]; then
            return 1
        fi
    done
    return 0
}

# 脱敏内容
redact_content() {
    local content="$1"
    local redacted="$content"
    
    # 脱敏常见的值（保留前缀和后缀，中间用 *** 代替）
    # password: xxx
    redacted=$(echo "$redacted" | sed -E 's/(password["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    redacted=$(echo "$redacted" | sed -E 's/(secret["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    redacted=$(echo "$redacted" | sed -E 's/(token["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    redacted=$(echo "$redacted" | sed -E 's/(api[_-]?key["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    redacted=$(echo "$redacted" | sed -E 's/(apikey["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    redacted=$(echo "$redacted" | sed -E 's/(private[_-]?key["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    redacted=$(echo "$redacted" | sed -E 's/(access[_-]?key["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    redacted=$(echo "$redacted" | sed -E 's/(aws[_-]?secret["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    
    # 脱敏 URL 连接字符串
    redacted=$(echo "$redacted" | sed -E 's/(mongodb:\/\/)[^@]+@/\1***REDACTED***@/gi')
    redacted=$(echo "$redacted" | sed -E 's/(redis:\/\/)[^@]+@/\1***REDACTED***@/gi')
    redacted=$(echo "$redacted" | sed -E 's/(mysql:\/\/)[^@]+@/\1***REDACTED***@/gi')
    redacted=$(echo "$redacted" | sed -E 's/(postgresql:\/\/)[^@]+@/\1***REDACTED***@/gi')
    redacted=$(echo "$redacted" | sed -E 's/(jdbc:[^?]+)(\?)/\1***REDACTED***\2/gi')
    
    # 脱敏数据库 URL
    redacted=$(echo "$redacted" | sed -E 's/(database[_-]?url["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    
    # 脱敏 Authorization header
    redacted=$(echo "$redacted" | sed -E 's/(Authorization["\s:=]+["'\'']?)(Bearer\s+)?[A-Za-z0-9._-]+/\1***REDACTED***/gi')
    
    # 脱敏常见的 key 值模式
    redacted=$(echo "$redacted" | sed -E 's/([A-Z0-9_]+_KEY["\s:=]+)([^"\s,;]+)/\1***REDACTED***/gi')
    
    echo "$redacted"
}

# 脱敏 diff 内容
redact_diff() {
    local diff_content="$1"
    if [ "$REDACT_SENSITIVE" = true ]; then
        redact_content "$diff_content"
    else
        echo "$diff_content"
    fi
}

# 检测敏感信息（不脱敏，仅检测）
detect_sensitive() {
    local file="$1"
    local found=()
    
    for pattern in "${SENSITIVE_PATTERNS[@]}"; do
        if grep -iq "$pattern" "$file" 2>/dev/null; then
            found+=("$pattern")
        fi
    done
    
    if [ ${#found[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️  警告: $file 可能包含敏感信息 (${found[*]})${NC}"
        return 1
    fi
    return 0
}

# 获取文件语言类型
get_file_lang() {
    local file="$1"
    local ext="${file##*.}"
    case "$ext" in
        js|jsx) echo "javascript" ;;
        ts|tsx) echo "typescript" ;;
        py) echo "python" ;;
        java) echo "java" ;;
        go) echo "go" ;;
        rs) echo "rust" ;;
        c|h) echo "c" ;;
        cpp|hpp) echo "cpp" ;;
        html|htm) echo "html" ;;
        css|scss|sass) echo "css" ;;
        json) echo "json" ;;
        yaml|yml) echo "yaml" ;;
        md) echo "markdown" ;;
        sh|bash) echo "bash" ;;
        sql) echo "sql" ;;
        env) echo "dotenv" ;;
        *) echo "text" ;;
    esac
}

# 跨平台剪贴板复制
copy_to_clipboard() {
    local file="$1"
    
    # Windows (Git Bash/MSYS2/Cygwin)
    if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" ]]; then
        if command -v powershell.exe &>/dev/null; then
            local win_path
            win_path=$(cygpath -w "$file" 2>/dev/null || echo "$file")
            powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "
                Set-Clipboard (Get-Content -Path '$win_path' -Raw -Encoding UTF8)
            " 2>/dev/null && return 0
        fi
        if command -v clip.exe &>/dev/null; then
            cat "$file" | clip.exe && return 0
        fi
    # macOS
    elif command -v pbcopy &>/dev/null; then
        cat "$file" | pbcopy && return 0
    # Linux (with X11)
    elif command -v xclip &>/dev/null; then
        cat "$file" | xclip -selection clipboard && return 0
    elif command -v wl-copy &>/dev/null; then
        cat "$file" | wl-copy && return 0
    fi
    return 1
}

# ============================================
# 报告生成函数
# ============================================

# 生成 Markdown 格式报告
generate_markdown_report() {
    local files="$1"
    local diff_content=$(git diff --cached -U$DIFF_CONTEXT)
    local redacted_diff=$(redact_diff "$diff_content")
    

    cat << EOF
# Git 变更分析报告
- 生成时间: $(date '+%Y-%m-%d %H:%M:%S')
- 仓库: $(basename "$(git rev-parse --show-toplevel)")
- 分支: $(git branch --show-current)


## 一、变更概览
### 统计信息
\`\`\`
$(git diff --cached --shortstat)
\`\`\`

### 变更文件列表
\`\`\`
$(git diff --cached --name-status)
\`\`\`

## 二、代码变更详情 (git diff --cached)
\`\`\`diff
${redacted_diff}
\`\`\`

EOF

    if [ "$INCLUDE_FULL_FILES" = true ]; then
        cat << EOF
## 三、涉及文件的完整内容（仅暂存区文件）
EOF
        
        while IFS= read -r file; do
            if [ -f "$file" ] && should_include_file "$file"; then
                local status=$(git diff --cached --name-status | grep -E "^(M|A|D)\s+$(echo "$file" | sed 's/\./\\./g')$" | head -1 | cut -f1)
                local lines=$(wc -l < "$file" 2>/dev/null || echo "0")
                local lang=$(get_file_lang "$file")
                local content=$(cat "$file" 2>/dev/null)
                
                # 对内容进行脱敏
                if [ "$REDACT_SENSITIVE" = true ]; then
                    content=$(redact_content "$content")
                fi
                
                echo "### 文件: $file [$status, $lines 行]"
                echo '```'"$lang"
                
                if [ "$lines" -gt "$MAX_FILE_SIZE" ]; then
                    echo "$content" | head -n "$MAX_FILE_SIZE"
                    echo -e "\n// ... [截断，共 $lines 行，仅显示前 $MAX_FILE_SIZE 行]"
                else
                    echo "$content"
                fi
                echo '```'
                echo ""
            fi
        done <<< "$files"
    fi

    cat << 'EOF'
## 四、AI 生成指令
请根据以上内容生成 Commit Message：
1. 格式: <type>(<scope>): <subject>
2. type: feat|fix|docs|style|refactor|perf|test|chore|ci|build|revert
3. subject 中文或英文 ≤50字符，body 2-4行说明原因
4. 仅输出 commit message，无额外文字/代码块
5. 回答放在 Markdown 代码块中，方便复制


EOF
if [ "$AI_ANALYSIS" = true ]; then
 AI_ANALYSIS_PROMPT=$(generate_ai_analysis_prompt)
cat << EOF
${AI_ANALYSIS_PROMPT}  
EOF
fi


}

# 生成 JSON 格式报告
generate_json_report() {
    local files="$1"
    local file_list="[]"
    local diff_content=$(git diff --cached -U$DIFF_CONTEXT)
    local redacted_diff=$(redact_diff "$diff_content")
    
    # 构建文件列表 JSON
    while IFS= read -r file; do
        if [ -f "$file" ] && should_include_file "$file"; then
            local status=$(git diff --cached --name-status | grep -E "^(M|A|D)\s+$(echo "$file" | sed 's/\./\\./g')$" | head -1 | cut -f1)
            local lines=$(wc -l < "$file" 2>/dev/null || echo "0")
            local content=""
            
            if [ "$INCLUDE_FULL_FILES" = true ] && [ "$lines" -le "$MAX_FILE_SIZE" ]; then
                local raw_content=$(cat "$file" 2>/dev/null)
                if [ "$REDACT_SENSITIVE" = true ]; then
                    raw_content=$(redact_content "$raw_content")
                fi
                content=$(echo "$raw_content" | jq -Rs .)
            fi
            
            file_list=$(echo "$file_list" | jq \
                --arg path "$file" \
                --arg status "$status" \
                --arg lines "$lines" \
                --arg content "$content" \
                '. += [{"path": $path, "status": $status, "lines": $lines|tonumber, "content": $content}]')
        fi
    done <<< "$files"
    
    jq -n \
        --arg time "$(date '+%Y-%m-%d %H:%M:%S')" \
        --arg repo "$(basename "$(git rev-parse --show-toplevel)")" \
        --arg branch "$(git branch --show-current)" \
        --arg stats "$(git diff --cached --shortstat)" \
        --arg diff "$redacted_diff" \
        --argjson files "$file_list" \
        --arg redacted "$REDACT_SENSITIVE" \
        '{
            timestamp: $time,
            repository: $repo,
            branch: $branch,
            stats: $stats,
            redacted: $redacted == "true",
            diff: $diff,
            files: $files
        }'
}

# 生成纯文本格式报告
generate_text_report() {
    local files="$1"
    local diff_content=$(git diff --cached -U$DIFF_CONTEXT)
    local redacted_diff=$(redact_diff "$diff_content")
    
    cat << EOF

Git 变更分析报告
生成时间: $(date '+%Y-%m-%d %H:%M:%S')
仓库: $(basename "$(git rev-parse --show-toplevel)")
分支: $(git branch --show-current)


[变更概览]
$(git diff --cached --shortstat)

[变更文件]
$(git diff --cached --name-status)

[代码变更详情]
${redacted_diff}

EOF

    if [ "$INCLUDE_FULL_FILES" = true ]; then
        echo "[完整文件内容]"
        echo ""
        while IFS= read -r file; do
            if [ -f "$file" ] && should_include_file "$file"; then
                echo "=== 文件: $file ==="
                local content=$(cat "$file" 2>/dev/null)
                if [ "$REDACT_SENSITIVE" = true ]; then
                    content=$(redact_content "$content")
                fi
                echo "$content"
                echo ""
                echo ""
            fi
        done <<< "$files"
    fi
}

# ============================================
# 交互式文件选择
# ============================================

interactive_select_files() {
    local all_files=($(git diff --cached --name-only))
    local selected_files=()
    
    echo -e "\n${BLUE}📋 暂存文件列表:${NC}"
    echo "----------------------------------------"
    
    for i in "${!all_files[@]}"; do
        local status=$(git diff --cached --name-status | grep -E "^(M|A|D)\s+${all_files[$i]}$" | cut -f1)
        echo "  $((i+1))) [$status] ${all_files[$i]}"
    done
    
    echo "----------------------------------------"
    echo -e "${YELLOW}选项:${NC}"
    echo "  a - 选择所有文件"
    echo "  q - 退出"
    echo ""
    read -p "请输入要包含的文件编号（空格分隔，如: 1 3 5）: " choice
    
    if [ "$choice" = "a" ]; then
        printf "%s\n" "${all_files[@]}"
        return
    elif [ "$choice" = "q" ]; then
        exit 0
    fi
    
    for num in $choice; do
        if [[ "$num" =~ ^[0-9]+$ ]] && [ "$num" -ge 1 ] && [ "$num" -le "${#all_files[@]}" ]; then
            selected_files+=("${all_files[$((num-1))]}")
        fi
    done
    
    printf "%s\n" "${selected_files[@]}"
}

# ============================================
# 主流程
# ============================================
generate_ai_analysis_prompt() {
    cat <<EOF
## 代码变更质量分析任务

你是一个专业的代码审查专家，请对以下 Git 暂存区的代码变更进行全面的质量评估。

### 评估维度（总分100分）
#### 1. 代码规范 (15分)
- 命名规范（变量、函数、类名是否清晰有意义）
- 缩进和格式是否统一
- 是否遵循语言最佳实践

#### 2. 代码复杂度 (25分)
- 圈复杂度是否过高
- 函数长度是否合理（建议 ≤50 行）
- 嵌套层级是否过深（建议 ≤3 层）

#### 3. 安全性 (20分)
- 是否有 SQL 注入/XSS 风险
- 敏感信息是否正确处理
- 输入验证是否充分

#### 4. 可维护性 (15分)
- 代码是否易于理解和修改
- 是否有适当的注释
- 是否有硬编码值

#### 5. 测试覆盖 (15分)
- 是否便于测试
- 是否有边界条件处理
- 错误处理是否完善

#### 6. 性能影响 (10分)
- 是否有明显的性能问题
- 算法复杂度是否合理

### 输出格式要求
请以 JSON 格式输出，包含以下字段：
\`\`\`json
{
  "total_score": 85,
  "dimensions": {
    "code_standard": 12,
    "complexity": 20,
    "security": 18,
    "maintainability": 13,
    "testing": 12,
    "performance": 10
  },
  "score_breakdown": {
    "code_standard": {
      "score": 12,
      "reason": "代码规范符合最佳实践"
       },
    "complexity": {
      "score": 20,
      "reason": "代码复杂度符合要求"
    },
    "security": {
      "score": 18,
      "reason": "代码符合安全规范"
    },
    "maintainability": {
      "score": 13,
      "reason": "代码可维护性符合要求"
    },
    "testing": {
      "score": 12,
      "reason": "代码测试覆盖符合要求"
    },
    "performance": {
      "score": 10,
      "reason": "代码性能影响符合要求"
    }
  },
  "recommendation": "approve|conditional|reject",
  "issues": [
    {
      "severity": "high|medium|low",
      "file": "src/auth.js",
      "line": 45,
      "message": "问题描述",
      "suggestion": "修复建议"
    }
  ],
  "strengths": ["代码亮点1", "代码亮点2"],
  "summary": "总体评价摘要",
  "commit_message_suggestion": "feat(scope): subject"
}
\`\`\`

### 评分标准
- 90-100分：优秀，直接提交
- 70-89分：良好，建议修复中低优先级问题
- 50-69分：及格，必须修复高优先级问题
- 0-49分：不合格，不建议提交

### recommendation 说明
- "approve": 总分 ≥80 且无高优先级问题
- "conditional": 总分 60-79 或有中优先级问题
- "reject": 总分 <60 或存在高优先级安全问题

请严格按 JSON 格式输出评估报告，不要包含任何额外解释。
EOF
}



main() {
    # 解析参数
    parse_args "$@"
    
    # 显示帮助
    if [ "$SHOW_HELP" = true ]; then
        show_help
        exit 0
    fi
    
    # 检查 Git 仓库
    if ! git rev-parse --git-dir &>/dev/null; then
        echo -e "${RED}❌ 错误: 当前目录不是 Git 仓库${NC}"
        exit 1
    fi
    
    # 检查暂存文件
    local staged=$(git diff --cached --name-only)
    if [ -z "$staged" ]; then
        echo -e "${YELLOW}⚠️  没有暂存的文件，请先执行: git add <文件>${NC}"
        exit 1
    fi
    
    # 加载额外配置
    load_exclude_patterns
    load_sensitive_patterns
    
    # 交互模式选择文件
    if [ "$INTERACTIVE_MODE" = true ]; then
        staged=$(interactive_select_files)
        if [ -z "$staged" ]; then
            echo -e "${YELLOW}⚠️  未选择任何文件${NC}"
            exit 0
        fi
    fi
    
    # 统计信息
    local file_count=$(echo "$staged" | wc -l)
    echo -e "${GREEN}[Git 变更分析器]${NC} 检测到 ${file_count} 个暂存文件"
    
    # 敏感信息检测
    if [ "$DETECT_SENSITIVE" = true ]; then
        echo -e "${BLUE}🔍 扫描敏感信息...${NC}"
        local sensitive_found=false
        while IFS= read -r file; do
            if [ -f "$file" ]; then
                if ! detect_sensitive "$file"; then
                    sensitive_found=true
                fi
            fi
        done <<< "$staged"
        
        if [ "$sensitive_found" = true ]; then
            if [ "$REDACT_SENSITIVE" = true ]; then
                echo -e "${YELLOW}⚠️  检测到敏感信息，将进行自动脱敏处理${NC}"
                echo -e "${BLUE}🔒 脱敏规则: 密码、密钥、token等敏感值将被替换为 ***REDACTED***${NC}"
            else
                echo -e "${YELLOW}⚠️  检测到敏感信息，但已跳过脱敏${NC}"
                read -p "是否继续？(y/N): " confirm
                if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
                    echo -e "${RED}已取消${NC}"
                    exit 0
                fi
            fi
        fi
    fi
    
    # 生成输出文件名
    if [ -z "$OUTPUT_FILE" ]; then
        # 创建输出目录（如果不存在）
        mkdir -p "$OUTPUT_DIR"
        OUTPUT_FILE="${OUTPUT_DIR}/git_context_$(date '+%Y%m%d_%H%M%S').${OUTPUT_FORMAT}"
    fi
    
    echo -e "${BLUE}⚙️  生成 ${OUTPUT_FORMAT} 格式报告...${NC}"
    if [ "$REDACT_SENSITIVE" = true ]; then
        echo -e "${BLUE}🔒 自动脱敏已启用${NC}"
    fi
    
    # 生成报告
    case "$OUTPUT_FORMAT" in
        json)
            generate_json_report "$staged" > "$OUTPUT_FILE"
            ;;
        text)
            generate_text_report "$staged" > "$OUTPUT_FILE"
            ;;
        markdown|*)
            generate_markdown_report "$staged" > "$OUTPUT_FILE"
            ;;
    esac
    
    # 复制到剪贴板
    echo -e "${BLUE}📋 复制到剪贴板...${NC}"
    if copy_to_clipboard "$OUTPUT_FILE"; then
        echo -e "${GREEN}✅ 已成功复制到系统剪贴板！${NC}"
        echo -e "${YELLOW}💡 现在可直接在 AI 对话框中粘贴 (Ctrl+V)${NC}"
    else
        echo -e "${YELLOW}⚠️  自动复制失败，请手动复制文件内容${NC}"
        echo -e "  打开: ${BLUE}${OUTPUT_FILE}${NC}"
    fi
    
    # 预览前几行
    echo -e "\n${BLUE}👀 报告预览:${NC}"
    echo "----------------------------------------"
    if [ "$OUTPUT_FORMAT" = "json" ]; then
        head -15 "$OUTPUT_FILE" | sed 's/^/  /'
    else
        head -12 "$OUTPUT_FILE" | sed 's/^/  /'
    fi
    echo "  ..."
    echo "----------------------------------------"
    echo -e "${GREEN}✅ 报告生成完成: ${OUTPUT_FILE}${NC}"
}

# 运行主函数
main "$@"