#!/bin/bash
# Agent Generator 配置验证脚本 v2.0
# 支持：基础验证 | 自动修复(--fix) | 优化建议(--recommend) | 性能检查(--performance)
# 适配：agent-gener v3.5+

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# 统计
PASS=0
FAIL=0
WARN=0
RECOMMENDATIONS=()
PERF_ISSUES=()
FIXES_APPLIED=0

# 参数解析
MODE="validate"
VERBOSE=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --fix)
            MODE="fix"
            shift
            ;;
        --recommend)
            MODE="recommend"
            shift
            ;;
        --performance)
            MODE="performance"
            shift
            ;;
        --all)
            MODE="all"
            shift
            ;;
        --verbose|-v)
            VERBOSE=true
            shift
            ;;
        --config)
            OPENCLAW_CONFIG_PATH="$2"
            shift 2
            ;;
        --help|-h)
            echo "用法: $0 [选项]"
            echo ""
            echo "选项:"
            echo "  --validate      基础验证（默认）"
            echo "  --fix           验证 + 自动修复"
            echo "  --recommend     验证 + 优化建议"
            echo "  --performance   验证 + 性能检查"
            echo "  --all           全部检查（fix + recommend + performance）"
            echo "  --config PATH   指定配置文件路径"
            echo "  --verbose, -v   详细输出"
            echo "  --help, -h      显示帮助"
            exit 0
            ;;
        *)
            echo "未知参数: $1"
            exit 1
            ;;
    esac
done

# 配置文件路径
CONFIG_FILE="${OPENCLAW_CONFIG_PATH:-$HOME/.openclaw/openclaw.json}"
AGENTS_DIR="$HOME/.openclaw/agents"
SHARED_DIR="$HOME/.openclaw/shared"

print_header() {
    echo -e "${BLUE}===========================================${NC}"
    echo -e "${BLUE}  Agent Generator 配置验证工具 v2.0${NC}"
    echo -e "${BLUE}  模式: ${CYAN}$MODE${NC}"
    echo -e "${BLUE}===========================================${NC}"
    echo ""
}

print_step() {
    local current=$1
    local total=$2
    local desc=$3
    echo -e "${YELLOW}[$current/$total] $desc...${NC}"
}

pass() { echo -e "  ${GREEN}✓${NC} $1"; ((PASS++)) || true; }
fail() { echo -e "  ${RED}✗${NC} $1"; ((FAIL++)) || true; }
warn() { echo -e "  ${YELLOW}⚠${NC} $1"; ((WARN++)) || true; }
recommend() { RECOMMENDATIONS+=("$1"); }
perf_issue() { PERF_ISSUES+=("$1"); }

# ============================================
# 检查函数
# ============================================

check_config_exists() {
    if [ ! -f "$CONFIG_FILE" ]; then
        fail "配置文件不存在：$CONFIG_FILE"
        return 1
    fi
    return 0
}

check_json_valid() {
    if python3 -m json.tool "$CONFIG_FILE" > /dev/null 2>&1; then
        pass "JSON 格式正确"
        return 0
    else
        fail "JSON 格式错误"
        echo "    请运行：python3 -m json.tool $CONFIG_FILE | less"
        return 1
    fi
}

check_agents_list() {
    if grep -q '"agents":' "$CONFIG_FILE" && grep -q '"list":' "$CONFIG_FILE"; then
        AGENT_COUNT=$(python3 -c "
import json
with open('$CONFIG_FILE') as f: d = json.load(f)
print(len(d.get('agents', {}).get('list', [])))
" 2>/dev/null || echo "0")
        pass "发现 $AGENT_COUNT 个 agent"
        return 0
    else
        fail "agents.list 配置缺失"
        return 1
    fi
}

check_bindings() {
    if grep -q '"bindings":' "$CONFIG_FILE"; then
        BINDING_COUNT=$(python3 -c "
import json
with open('$CONFIG_FILE') as f: d = json.load(f)
print(len(d.get('bindings', [])))
" 2>/dev/null || echo "0")
        pass "发现 $BINDING_COUNT 个路由绑定"
        if [ "$BINDING_COUNT" -gt 20 ]; then
            perf_issue "Bindings 数量 ($BINDING_COUNT) 较多，可能影响路由匹配性能"
            recommend "考虑合并相似绑定规则，减少 bindings 数量"
        fi
        if grep -q '"peer":' "$CONFIG_FILE"; then
            pass "包含 peer 路由配置"
        else
            warn "未使用 peer 路由（建议配置群组路由）"
            recommend "使用 peer 路由配置群组绑定，比 account-only 匹配更精确"
        fi
        return 0
    else
        warn "未配置 bindings（单 agent 模式可以忽略）"
        return 1
    fi
}

check_feishu_channels() {
    if grep -q '"feishu":' "$CONFIG_FILE"; then
        pass "飞书渠道已配置"
        ACCOUNT_COUNT=$(python3 -c "
import json
with open('$CONFIG_FILE') as f: d = json.load(f)
print(len(d.get('channels', {}).get('feishu', {}).get('accounts', {})))
" 2>/dev/null || echo "0")
        pass "配置了 $ACCOUNT_COUNT 个飞书账号"
        if [ "$ACCOUNT_COUNT" -gt 10 ]; then
            perf_issue "飞书账号数 ($ACCOUNT_COUNT) 较多，单 agent 启动开销会增大"
        fi
        if grep -q '"requireMention":' "$CONFIG_FILE"; then
            pass "提及门控已启用"
        else
            warn "未启用提及门控（多 agent 群聊建议启用）"
            recommend "在群组配置中加 requireMention: true，避免多 agent 同时响应"
        fi
        # 凭证预检（来自 4 项优化建议 ②）
        if [ "$MODE" = "fix" ] || [ "$MODE" = "all" ]; then
            echo -e "  ${CYAN}→ 凭证预检（来自 4 项优化建议 ②）...${NC}"
            CONFIG_FILE="$CONFIG_FILE" check_feishu_credentials
        fi
        return 0
    else
        warn "未配置飞书渠道"
        return 1
    fi
}

check_feishu_credentials() {
    # 验证每个飞书账号的 appId/appSecret 格式
    local cfg="${CONFIG_FILE:-$HOME/.openclaw/openclaw.json}"
    python3 - "$cfg" << 'EOF'
import json, sys
try:
    with open(sys.argv[1]) as f:
        d = json.load(f)
    accounts = d.get('channels', {}).get('feishu', {}).get('accounts', {})
    if not accounts:
        print("    ⚠ 未配置飞书账号")
    for name, acct in accounts.items():
        appid = acct.get('appId', '')
        secret = acct.get('appSecret', '')
        if not appid.startswith('cli_'):
            print(f"    ⚠ {name}: appId 格式异常 (应以 cli_ 开头)")
        if len(secret) < 20:
            print(f"    ⚠ {name}: appSecret 长度过短 ({len(secret)}字符)，可能不完整")
        elif '…' in secret:
            print(f"    ⚠ {name}: appSecret 包含脱敏符 '…'，可能是占位符")
        else:
            print(f"    ✓ {name}: 凭证格式 OK")
except Exception as e:
    print(f"    ⚠ 凭证预检失败: {e}")
EOF
}

check_agent_to_agent() {
    if grep -q '"agentToAgent":' "$CONFIG_FILE"; then
        if grep -q '"enabled": true' "$CONFIG_FILE"; then
            pass "agentToAgent 已启用"
            if grep -q '"allow":' "$CONFIG_FILE"; then
                pass "配置了允许列表"
            else
                warn "未配置 allow 列表（默认允许所有）"
                recommend "配置 agentToAgent.allow 显式白名单，提升安全性"
            fi
        else
            warn "agentToAgent 未启用"
            recommend "启用 agentToAgent.enabled，跨 agent 协作需要它"
        fi
        return 0
    else
        warn "未配置 agentToAgent（单 agent 模式可以忽略）"
        recommend "多 agent 场景下，添加 agentToAgent 配置"
        return 1
    fi
}

check_models() {
    if grep -q '"models":' "$CONFIG_FILE"; then
        MODEL_COUNT=$(grep -o 'modelstudio/' "$CONFIG_FILE" | wc -l | tr -d ' ')
        pass "配置了 $MODEL_COUNT 个模型"
        if grep -q '"primary":' "$CONFIG_FILE"; then
            PRIMARY_MODEL=$(grep -o '"primary": "[^"]*"' "$CONFIG_FILE" | head -1 | sed 's/.*: "\(.*\)"/\1/')
            pass "主模型配置：$PRIMARY_MODEL"
        else
            warn "未配置主模型"
            recommend "在 model.primary 指定 agent 主模型"
        fi
        return 0
    else
        warn "未配置 models（将使用默认模型）"
        recommend "为每个 agent 配置专用模型（researcher → qwen3-max，coder → qwen3-coder-next）"
        return 1
    fi
}

check_agent_workspaces() {
    if [ -d "$AGENTS_DIR" ]; then
        WORKSPACE_COUNT=$(ls -d "$AGENTS_DIR"/*/ 2>/dev/null | wc -l | tr -d ' ')
        pass "发现 $WORKSPACE_COUNT 个 agent 工作区"
        if [ "$WORKSPACE_COUNT" -gt 15 ]; then
            perf_issue "Agent 数量 ($WORKSPACE_COUNT) 较多，gateway 启动时间会明显变长"
            recommend "考虑合并角色相近的 agent，控制在 10 个以内"
        fi
        for agent_dir in "$AGENTS_DIR"/*/; do
            if [ -d "$agent_dir" ]; then
                agent_name=$(basename "$agent_dir")
                if [ -f "$agent_dir/agent/models.json" ]; then
                    pass "    $agent_name: models.json 存在"
                else
                    warn "    $agent_name: models.json 缺失"
                    if [ "$MODE" = "fix" ] || [ "$MODE" = "all" ]; then
                        echo -e "    ${CYAN}→ 正在补建 models.json...${NC}"
                        mkdir -p "$agent_dir/agent"
                        echo '{"primary":"modelstudio/qwen3.5-plus"}' > "$agent_dir/agent/models.json"
                        ((FIXES_APPLIED++)) || true
                    fi
                fi
            fi
        done
        return 0
    else
        fail "agents 目录不存在：$AGENTS_DIR"
        return 1
    fi
}

check_shared_kb() {
    if [ -d "$SHARED_DIR" ]; then
        pass "共享知识库目录存在"
        if [ -f "$SHARED_DIR/tasks.md" ]; then
            pass "    tasks.md 存在"
        else
            warn "    tasks.md 缺失（建议创建任务看板）"
        fi
        if [ -f "$SHARED_DIR/board.md" ]; then
            pass "    board.md 存在"
        else
            warn "    board.md 缺失（建议创建公告栏）"
        fi
        # 飞书群发脚本检查（来自 6 月 3 日生产经验）
        if [ -f "$SHARED_DIR/scripts/feishu_send_group.py" ]; then
            pass "    feishu_send_group.py 存在（飞书群发能力就绪）"
        else
            warn "    feishu_send_group.py 缺失（飞书群发能力受限）"
            recommend "部署 feishu_send_group.py v3（6 Agent 飞书群能力完整方案）"
        fi
        return 0
    else
        warn "共享知识库目录不存在（多 agent 协作建议创建）"
        return 1
    fi
}

check_performance() {
    echo -e "${CYAN}=== 性能专项检查 ===${NC}"
    # 配置文件大小
    CONFIG_SIZE=$(stat -f%z "$CONFIG_FILE" 2>/dev/null || echo 0)
    if [ "$CONFIG_SIZE" -gt 51200 ]; then
        perf_issue "配置文件较大 ($CONFIG_SIZE 字节 > 50KB)，加载时会增加启动时间"
    fi
    # bindings 数量
    BINDING_COUNT=$(grep -c '"agentId":' "$CONFIG_FILE" 2>/dev/null || echo 0)
    if [ "$BINDING_COUNT" -gt 30 ]; then
        perf_issue "Bindings 数量 ($BINDING_COUNT) 过多，建议精简到 20 以内"
    fi
    # sessions 可见性
    if grep -q '"visibility": "all"' "$CONFIG_FILE"; then
        perf_issue "sessions.visibility = all，跨 agent 同步成本高"
        recommend "如无强需求，改为 \"own\" 可减少 session 同步开销"
    fi
    # agentToAgent allow 列表
    ALLOW_COUNT=$(python3 -c "
import json
with open('$CONFIG_FILE') as f: d = json.load(f)
print(len(d.get('tools', {}).get('agentToAgent', {}).get('allow', [])))
" 2>/dev/null || echo 0)
    if [ "$ALLOW_COUNT" -gt 10 ]; then
        perf_issue "agentToAgent.allow 列表过长 ($ALLOW_COUNT)"
    fi
}

print_recommendations() {
    if [ ${#RECOMMENDATIONS[@]} -eq 0 ]; then
        echo -e "  ${GREEN}无优化建议，配置已是最佳实践${NC}"
        return
    fi
    echo -e "${CYAN}=== 优化建议 ===${NC}"
    local i=1
    for rec in "${RECOMMENDATIONS[@]}"; do
        echo -e "  ${YELLOW}$i.${NC} $rec"
        ((i++)) || true
    done
}

print_perf_issues() {
    if [ ${#PERF_ISSUES[@]} -eq 0 ]; then
        echo -e "  ${GREEN}无性能问题${NC}"
        return
    fi
    echo -e "${CYAN}=== 性能问题 ===${NC}"
    local i=1
    for issue in "${PERF_ISSUES[@]}"; do
        echo -e "  ${RED}$i.${NC} $issue"
        ((i++)) || true
    done
}

print_summary() {
    echo ""
    echo -e "${BLUE}===========================================${NC}"
    echo -e "${BLUE}  验证结果${NC}"
    echo -e "${BLUE}===========================================${NC}"
    echo ""
    echo -e "通过：${GREEN}$PASS${NC}"
    echo -e "失败：${RED}$FAIL${NC}"
    echo -e "警告：${YELLOW}$WARN${NC}"
    if [ "$FIXES_APPLIED" -gt 0 ]; then
        echo -e "已修复：${CYAN}$FIXES_APPLIED${NC}"
    fi
    echo ""

    if [ "$MODE" = "recommend" ] || [ "$MODE" = "all" ]; then
        print_recommendations
        echo ""
    fi
    if [ "$MODE" = "performance" ] || [ "$MODE" = "all" ]; then
        print_perf_issues
        echo ""
    fi

    if [ $FAIL -gt 0 ]; then
        echo -e "${RED}❌ 配置存在错误${NC}"
        echo "建议：'openclaw doctor --fix' 或重新执行本脚本 --fix 模式"
        exit 1
    elif [ $WARN -gt 5 ] || [ ${#RECOMMENDATIONS[@]} -gt 5 ]; then
        echo -e "${YELLOW}⚠️  配置基本正确，但有多个警告/建议${NC}"
        echo "建议：'openclaw agents validate --all' 查看详细优化项"
        exit 0
    elif [ ${#PERF_ISSUES[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️  配置有性能问题需关注${NC}"
        exit 0
    else
        echo -e "${GREEN}✅ 配置验证通过！${NC}"
        echo ""
        echo "下一步:"
        echo "  - 运行 'openclaw gateway restart' 重启网关"
        echo "  - 在飞书群中测试消息路由"
        echo "  - 参考文档：references/multi-agent-collaboration-best-practices.md"
        exit 0
    fi
}

# ============================================
# 主流程
# ============================================
main() {
    print_header

    if ! check_config_exists; then
        echo ""
        echo "请先初始化配置或指定 --config 路径"
        exit 1
    fi
    echo -e "${BLUE}配置文件：$CONFIG_FILE${NC}"
    echo ""

    local total=8
    [ "$MODE" = "all" ] && total=9

    print_step 1 $total "验证 JSON 格式"
    check_json_valid || true

    print_step 2 $total "检查 agents.list 配置"
    check_agents_list || true

    print_step 3 $total "检查 bindings 配置"
    check_bindings || true

    print_step 4 $total "检查 channels 配置"
    check_feishu_channels || true

    print_step 5 $total "检查 agentToAgent 配置"
    check_agent_to_agent || true

    print_step 6 $total "检查模型配置"
    check_models || true

    print_step 7 $total "检查 agent 工作区"
    check_agent_workspaces || true

    print_step 8 $total "检查共享知识库"
    check_shared_kb || true

    if [ "$MODE" = "all" ]; then
        print_step 9 $total "性能专项检查"
        check_performance
    fi

    print_summary
}

main "$@"
