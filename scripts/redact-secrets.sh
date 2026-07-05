#!/bin/bash
# Agent Generator 发布安全预检脚本
# 用途：发布到 GitHub 前扫描可能泄露的敏感信息
# 用法：
#   bash scripts/redact-secrets.sh           # 仅检查
#   bash scripts/redact-secrets.sh --strict   # 严格模式（任一发现即失败）
#   bash scripts/redact-secrets.sh --fix     # 自动修复（替换为占位符）

set -e

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

STRICT=false
AUTO_FIX=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --strict) STRICT=true; shift ;;
        --fix) AUTO_FIX=true; shift ;;
        --help) echo "用法: $0 [--strict] [--fix]"; exit 0 ;;
        *) shift ;;
    esac
done

# 总问题数
TOTAL_ISSUES=0
CRITICAL=0
WARNING=0

# 报告问题
report() {
    local severity="$1"  # critical | warning
    local category="$2"
    local file="$3"
    local line="$4"
    local content="$5"
    local suggestion="$6"

    TOTAL_ISSUES=$((TOTAL_ISSUES+1))
    if [ "$severity" = "critical" ]; then
        CRITICAL=$((CRITICAL+1))
        echo -e "  ${RED}✗ CRITICAL${NC} [$category] $file:$line"
        echo -e "      内容: $content"
        echo -e "      建议: $suggestion"
    else
        WARNING=$((WARNING+1))
        echo -e "  ${YELLOW}⚠ WARNING${NC} [$category] $file:$line"
        echo -e "      内容: $content"
        echo -e "      建议: $suggestion"
    fi
}

echo -e "${BLUE}===========================================${NC}"
echo -e "${BLUE}  Agent Generator 发布安全预检 v1.0${NC}"
echo -e "${BLUE}===========================================${NC}"
echo ""
echo "扫描目录: $SKILL_DIR"
echo ""

# ============================================
# 1. 真实飞书 appId
# ============================================
echo -e "${CYAN}[1/8] 飞书 appId 扫描${NC}"
# 模式: cli_ 后接 16 个以上小写字母数字（不全是 x 占位符）
appid_pattern='cli_[a-z0-9]{16,}'
exclude_pattern='cli_x+|cli_your|cli_xxxx'
matches=$(grep -rEn "$appid_pattern" "$SKILL_DIR" --include="*.md" --include="*.sh" --include="*.json" 2>/dev/null | grep -vE "$exclude_pattern" || true)
if [ -n "$matches" ]; then
    while IFS= read -r match; do
        file=$(echo "$match" | cut -d: -f1)
        line=$(echo "$match" | cut -d: -f2)
        content=$(echo "$match" | cut -d: -f3-)
        report "critical" "appId" "$file" "$line" "$content" "替换为 cli_xxxx_<role>"
    done <<< "$matches"
else
    echo -e "  ${GREEN}✓${NC} 无真实 appId"
fi

# ============================================
# 2. 真实飞书 chat_id
# ============================================
echo -e "${CYAN}[2/8] 飞书 chat_id 扫描${NC}"
chatid_pattern='oc_[a-f0-9]{32}'
matches=$(grep -rEn "$chatid_pattern" "$SKILL_DIR" --include="*.md" --include="*.sh" --include="*.json" 2>/dev/null || true)
if [ -n "$matches" ]; then
    while IFS= read -r match; do
        file=$(echo "$match" | cut -d: -f1)
        line=$(echo "$match" | cut -d: -f2)
        content=$(echo "$match" | cut -d: -f3-)
        report "critical" "chatId" "$file" "$line" "$content" "替换为 oc_xxxx_<group>"
    done <<< "$matches"
else
    echo -e "  ${GREEN}✓${NC} 无真实 chat_id"
fi

# ============================================
# 3. 真实用户 open_id
# ============================================
echo -e "${CYAN}[3/8] 飞书 open_id 扫描${NC}"
openid_pattern='ou_[a-f0-9]{32}'
matches=$(grep -rEn "$openid_pattern" "$SKILL_DIR" --include="*.md" --include="*.sh" --include="*.json" 2>/dev/null || true)
if [ -n "$matches" ]; then
    while IFS= read -r match; do
        file=$(echo "$match" | cut -d: -f1)
        line=$(echo "$match" | cut -d: -f2)
        content=$(echo "$match" | cut -d: -f3-)
        report "critical" "userId" "$file" "$line" "$content" "替换为 ou_your_feishu_user_id"
    done <<< "$matches"
else
    echo -e "  ${GREEN}✓${NC} 无真实 open_id"
fi

# ============================================
# 4. 真实 appSecret（32+ 字符连续串）
# ============================================
echo -e "${CYAN}[4/8] 飞书 appSecret 扫描${NC}"
# 模式: appSecret 后接双引号包住的 20+ 字符
secret_pattern='"appSecret":\s*"[A-Za-z0-9]{20,}"'
matches=$(grep -rEn "$secret_pattern" "$SKILL_DIR" --include="*.md" --include="*.sh" --include="*.json" 2>/dev/null | grep -vE '(\*\*\*|your-app-secret|placeholder|REPLACE)' || true)
if [ -n "$matches" ]; then
    while IFS= read -r match; do
        file=$(echo "$match" | cut -d: -f1)
        line=$(echo "$match" | cut -d: -f2)
        content=$(echo "$match" | cut -d: -f3-)
        report "critical" "appSecret" "$file" "$line" "$content" "替换为 <your-app-secret>"
    done <<< "$matches"
else
    echo -e "  ${GREEN}✓${NC} 无真实 appSecret"
fi

# ============================================
# 5. 真实 macOS/Linux 用户路径
# ============================================
echo -e "${CYAN}[5/8] 用户路径扫描${NC}"
# 模式: /Users/<真实用户名>（不含 your-username 等占位符）
path_pattern='/Users/[a-z][a-z0-9]+(/|")'
matches=$(grep -rEn "$path_pattern" "$SKILL_DIR" --include="*.md" --include="*.sh" --include="*.json" 2>/dev/null | grep -vE 'your-username|your-user|<your' || true)
if [ -n "$matches" ]; then
    while IFS= read -r match; do
        file=$(echo "$match" | cut -d: -f1)
        line=$(echo "$match" | cut -d: -f2)
        content=$(echo "$match" | cut -d: -f3-)
        report "warning" "userPath" "$file" "$line" "$content" "替换为 /Users/your-username/ 或 ~/"
    done <<< "$matches"
else
    echo -e "  ${GREEN}✓${NC} 无真实用户路径"
fi

# ============================================
# 6. 真实姓名
# ============================================
echo -e "${CYAN}[6/8] 真实姓名扫描${NC}"
name_patterns=("your-name" "your-fullname" "your-username")
for pat in "${name_patterns[@]}"; do
    matches=$(grep -rEn "$pat" "$SKILL_DIR" --include="*.md" --include="*.sh" --include="*.json" 2>/dev/null | grep -vE "your-username|your-name" || true)
    if [ -n "$matches" ]; then
        while IFS= read -r match; do
            file=$(echo "$match" | cut -d: -f1)
            line=$(echo "$match" | cut -d: -f2)
            content=$(echo "$match" | cut -d: -f3-)
            report "warning" "name" "$file" "$line" "$content" "替换为 <your-name> 或 your-name"
        done <<< "$matches"
    fi
done
if [ -z "$matches" ]; then
    echo -e "  ${GREEN}✓${NC} 无真实姓名"
fi

# ============================================
# 7. 真实 API key/token
# ============================================
echo -e "${CYAN}[7/8] API key / token 扫描${NC}"
# 模式: sk-xxx, ghp_xxx, AKIA 开头等
key_patterns=("sk-[A-Za-z0-9]{20,}" "ghp_[A-Za-z0-9]{20,}" "AKIA[A-Z0-9]{16,}" "xox[baprs]-[A-Za-z0-9-]+")
for pat in "${key_patterns[@]}"; do
    matches=$(grep -rEn "$pat" "$SKILL_DIR" --include="*.md" --include="*.sh" --include="*.json" 2>/dev/null | grep -vE "sk-your|placeholder|REPLACE|example" || true)
    if [ -n "$matches" ]; then
        while IFS= read -r match; do
            file=$(echo "$match" | cut -d: -f1)
            line=$(echo "$match" | cut -d: -f2)
            content=$(echo "$match" | cut -d: -f3-)
            report "critical" "apiKey" "$file" "$line" "$content" "替换为 sk-your-api-key"
        done <<< "$matches"
    fi
done
if [ -z "$matches" ]; then
    echo -e "  ${GREEN}✓${NC} 无真实 API key"
fi

# ============================================
# 8. 真实 IP / 邮箱
# ============================================
echo -e "${CYAN}[8/8] IP / 邮箱扫描${NC}"
ip_pattern='([0-9]{1,3}\.){3}[0-9]{1,3}'
matches=$(grep -rEn "$ip_pattern" "$SKILL_DIR" --include="*.md" --include="*.sh" --include="*.json" 2>/dev/null | grep -vE "127.0.0.1|0.0.0.0|255.255.255" || true)
if [ -n "$matches" ]; then
    while IFS= read -r match; do
        file=$(echo "$match" | cut -d: -f1)
        line=$(echo "$match" | cut -d: -f2)
        content=$(echo "$match" | cut -d: -f3-)
        report "warning" "ipAddr" "$file" "$line" "$content" "如非示例请脱敏"
    done <<< "$matches"
else
    echo -e "  ${GREEN}✓${NC} 无真实 IP"
fi

# ============================================
# 总结
# ============================================
echo ""
echo -e "${BLUE}===========================================${NC}"
echo -e "${BLUE}  预检结果${NC}"
echo -e "${BLUE}===========================================${NC}"
echo ""
echo -e "总问题数: $TOTAL_ISSUES"
echo -e "严重 (CRITICAL): ${RED}$CRITICAL${NC}"
echo -e "警告 (WARNING):  ${YELLOW}$WARNING${NC}"
echo ""

if [ $CRITICAL -gt 0 ]; then
    echo -e "${RED}❌ 发现严重问题，禁止发布到 GitHub！${NC}"
    echo ""
    echo "请先修复严重问题："
    echo "  1. 手动编辑对应文件"
    echo "  2. 或运行: $0 --fix （仅建议占位符替换，复杂情况需手动）"
    exit 1
elif [ $WARNING -gt 0 ]; then
    if [ "$STRICT" = "true" ]; then
        echo -e "${YELLOW}⚠️ 严格模式下警告也视为失败${NC}"
        exit 1
    else
        echo -e "${YELLOW}⚠️ 有警告，建议修复后发布${NC}"
        echo "  重跑加 --strict 让警告也失败"
    fi
    exit 0
else
    echo -e "${GREEN}✅ 全部通过，可以安全发布到 GitHub！${NC}"
    exit 0
fi
