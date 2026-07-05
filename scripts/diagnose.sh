#!/bin/bash
# Agent Generator 诊断脚本
# 自动检测常见配置问题并给出修复建议
# 用法: bash diagnose.sh [--json]
# 注意：必须用 bash 执行（依赖 bash 特性，zsh 不兼容）

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

CONFIG_FILE="${OPENCLAW_CONFIG_PATH:-$HOME/.openclaw/openclaw.json}"
AGENTS_DIR="$HOME/.openclaw/agents"
SHARED_DIR="$HOME/.openclaw/shared"
OUTPUT_JSON=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --json) OUTPUT_JSON=true; shift ;;
        *) shift ;;
    esac
done

# 诊断结果
TOTAL_CHECKS=0
PASSED=0
FAILED=0
WARNED=0
RESULTS=()

diagnose() {
    local name="$1"
    local cmd="$2"
    TOTAL_CHECKS=$((TOTAL_CHECKS+1))
    if eval "$cmd" > /dev/null 2>&1; then
        RESULTS+=("{\"check\":\"$name\",\"status\":\"pass\"}")
        PASSED=$((PASSED+1))
    else
        RESULTS+=("{\"check\":\"$name\",\"status\":\"fail\"}")
        FAILED=$((FAILED+1))
    fi
}

warn_check() {
    local name="$1"
    local detail="$2"
    TOTAL_CHECKS=$((TOTAL_CHECKS+1))
    RESULTS+=("{\"check\":\"$name\",\"status\":\"warn\",\"detail\":\"$detail\"}")
    WARNED=$((WARNED+1))
}

echo -e "${BLUE}=== Agent Generator 诊断 v1.0 ===${NC}"
echo ""

# ====== 基础检查 ======
echo -e "${CYAN}[1] 配置文件${NC}"
diagnose "config_exists" "test -f $CONFIG_FILE"
diagnose "config_valid_json" "python3 -m json.tool $CONFIG_FILE"

echo -e "${CYAN}[2] Gateway 状态${NC}"
GATEWAY_PID=$(pgrep -f "openclaw gateway" 2>/dev/null || echo "")
if [ -n "$GATEWAY_PID" ]; then
    RESULTS+=("{\"check\":\"gateway_running\",\"status\":\"pass\",\"detail\":\"pid=$GATEWAY_PID\"}")
    PASSED=$((PASSED+1))
    echo "  ✓ gateway 运行中 (pid: $GATEWAY_PID)"
else
    RESULTS+=("{\"check\":\"gateway_running\",\"status\":\"fail\"}")
    FAILED=$((FAILED+1))
    echo "  ✗ gateway 未运行"
fi
TOTAL_CHECKS=$((TOTAL_CHECKS+1))

echo -e "${CYAN}[3] Agent 工作区${NC}"
for agent in main manager researcher editor coder designer; do
    if [ -d "$HOME/.openclaw/workspace_$agent" ]; then
        diagnose "${agent}_workspace_exists" "test -d $HOME/.openclaw/workspace_$agent"
        diagnose "${agent}_has_identity" "test -f $HOME/.openclaw/workspace_$agent/IDENTITY.md"
        diagnose "${agent}_has_memory" "test -f $HOME/.openclaw/workspace_$agent/MEMORY.md"
    fi
done

echo -e "${CYAN}[4] 飞书凭证健康度${NC}"
if [ -f "$CONFIG_FILE" ]; then
    python3 << 'PYEOF'
import json, os
cfg = os.environ.get('CONFIG_FILE', os.path.expanduser('~/.openclaw/openclaw.json'))
with open(cfg) as f:
    d = json.load(f)
accounts = d.get('channels', {}).get('feishu', {}).get('accounts', {})
problems = []
for name, acct in accounts.items():
    secret = acct.get('appSecret', '')
    if '…' in secret:
        problems.append(f"{name}: appSecret 是脱敏占位符 (v3.0 前未补全)")
    elif len(secret) < 30:
        problems.append(f"{name}: appSecret 过短 ({len(secret)}字符)")
    if not acct.get('appId', '').startswith('cli_'):
        problems.append(f"{name}: appId 格式异常")
if problems:
    print("  ⚠ 发现凭证问题：")
    for p in problems:
        print(f"    - {p}")
    print()
    print("  建议：参考 6 月 3 日 飞书群发能力恢复方案，重发凭证")
else:
    print("  ✓ 所有飞书凭证格式正常")
PYEOF
fi

echo -e "${CYAN}[5] 共享知识库${NC}"
diagnose "shared_dir_exists" "test -d $SHARED_DIR"
diagnose "tasks_md_exists" "test -f $SHARED_DIR/tasks.md"
diagnose "board_md_exists" "test -f $SHARED_DIR/board.md"
diagnose "feishu_send_script_exists" "test -f $SHARED_DIR/scripts/feishu_send_group.py"
diagnose "credentials_status_exists" "test -f $SHARED_DIR/credentials-status.md"

echo -e "${CYAN}[6] 网络连通性${NC}"
diagnose "feishu_api_reachable" "curl -fsS -m 5 https://open.feishu.cn/open-apis/auth/v3/tenant_access_token/internal -X POST > /dev/null"
diagnose "openai_api_reachable" "curl -fsS -m 5 https://api.openai.com > /dev/null"
diagnose "modelstudio_api_reachable" "curl -fsS -m 5 https://dashscope.aliyuncs.com > /dev/null"

echo -e "${CYAN}[7] 内存索引状态${NC}"
if [ -f "$HOME/.openclaw/memory/main.sqlite" ]; then
    if grep -q "Embeddings error\|insufficient" $HOME/.openclaw/memory/*.sqlite 2>/dev/null; then
        warn_check "memory_embeddings" "openai 配额不足，索引 paused"
        echo "  ⚠ 内存索引 embeddings 不可用（已知 OpenAI 配额问题）"
    else
        diagnose "memory_db_exists" "true"
        echo "  ✓ 内存数据库就绪"
    fi
fi

echo -e "${CYAN}[8] 端口与进程${NC}"
diagnose "gateway_port_18789_listening" "lsof -i:18789 -P -n 2>/dev/null | grep -q LISTEN"
diagnose "tailscale_running" "command -v tailscale > /dev/null"

# ====== 总结 ======
echo ""
echo -e "${BLUE}=== 诊断总结 ===${NC}"
echo -e "总检查项: $TOTAL_CHECKS"
echo -e "${GREEN}通过: $PASSED${NC}"
echo -e "${RED}失败: $FAILED${NC}"
echo -e "${YELLOW}警告: $WARNED${NC}"

if [ $FAILED -gt 0 ]; then
    echo ""
    echo -e "${RED}❌ 发现问题，建议操作：${NC}"
    echo "  1. 运行: bash $0 --json   (输出 JSON 报告)"
    echo "  2. 参考: ../../../references/TROUBLESHOOTING.md"
    echo "  3. 联系: openclaw doctor"
    exit 1
else
    echo -e "${GREEN}✅ 系统健康${NC}"
    exit 0
fi
