#!/bin/bash
# interactive-create.sh v2.0
# 增强版交互式 Agent 创建向导
# 新增：模型选择、群组路由、模板选择、agent 通信配置

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OPENCLAW_DIR="$HOME/.openclaw"

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# 横幅
echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║${NC}  ${CYAN}OpenClaw Agent Generator${NC}                            ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  ${CYAN}Create independent AI agents (v2.0 增强版)${NC}            ${BLUE}║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""

# ============================================
# Step 0: 模式选择
# ============================================
echo -e "${YELLOW}Step 0/7: 选择创建模式${NC}"
echo "─────────────────────────"
echo "1) 交互式向导（逐步配置）"
echo "2) 模板部署（4 人媒体 / 6 人技术 / 客服团队）"
echo "3) 快速创建（仅 role + Feishu）"
echo ""
read -p "请选择 (1/2/3) [1]: " MODE
MODE=${MODE:-1}
echo ""

# ============================================
# 模式 2: 模板部署
# ============================================
if [ "$MODE" = "2" ]; then
    echo -e "${YELLOW}可选模板：${NC}"
    echo "1) 4 人自媒体团队（main + manager + researcher + editor）"
    echo "2) 6 人技术团队（+ architect + coder + tester + ops）"
    echo "3) 客服团队（main + support + kb + escalation）"
    echo ""
    read -p "请选择模板 (1/2/3): " TPL
    case $TPL in
        1) bash "$SCRIPT_DIR/../examples/4-person-media-team/scripts/setup.sh" ;;
        2) bash "$SCRIPT_DIR/../examples/6-person-tech-team/scripts/setup.sh" ;;
        3) bash "$SCRIPT_DIR/../examples/customer-service-team/scripts/setup.sh" ;;
        *) echo "无效选择"; exit 1 ;;
    esac
    echo ""
    echo -e "${GREEN}✅ 模板部署完成${NC}"
    echo -e "${YELLOW}下一步：${NC}"
    echo "  1. 编辑 ~/.openclaw/openclaw.json 替换占位符"
    echo "  2. openclaw gateway restart"
    echo "  3. bash $SCRIPT_DIR/../scripts/validate-config.sh --all"
    exit 0
fi

# ============================================
# Step 1: Agent 身份
# ============================================
echo -e "${YELLOW}Step 1/7: Agent 身份${NC}"
echo "─────────────────────"
echo ""
echo "Agent 角色（用于命名工作区）"
echo "示例：customer-service, coding-assistant, research-helper"
echo ""
read -p "Role 名称（小写字母+连字符，3-30 字符）: " ROLE

# 校验
if [[ ! "$ROLE" =~ ^[a-z0-9-]+$ ]]; then
    echo -e "${RED}❌ Role 只能含小写字母、数字、连字符${NC}"
    exit 1
fi
if [[ ${#ROLE} -lt 3 || ${#ROLE} -gt 30 ]]; then
    echo -e "${RED}❌ Role 长度 3-30${NC}"
    exit 1
fi
if [ -d "$OPENCLAW_DIR/workspace_$ROLE" ]; then
    echo -e "${RED}❌ Role '$ROLE' 已存在${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Role: $ROLE${NC}"
echo ""

# ============================================
# Step 2: 模型选择（v3.2 关键特性）
# ============================================
echo -e "${YELLOW}Step 2/7: AI 模型选择${NC}"
echo "─────────────────────"
echo ""
echo " 1) qwen3.5-plus    — 平衡（推荐 manager/ops）"
echo " 2) qwen3-max       — 深度（推荐 researcher/editor/architect）"
echo " 3) qwen3-coder-next — 编码（推荐 coder/tester）"
echo " 4) qwen3-vl-max    — 多模态（推荐 designer）"
echo " 5) 自定义"
echo ""
read -p "请选择 (1-5) [1]: " MODEL_CHOICE
MODEL_CHOICE=${MODEL_CHOICE:-1}
case $MODEL_CHOICE in
    1) SELECTED_MODEL="modelstudio/qwen3.5-plus" ;;
    2) SELECTED_MODEL="modelstudio/qwen3-max" ;;
    3) SELECTED_MODEL="modelstudio/qwen3-coder-next" ;;
    4) SELECTED_MODEL="modelstudio/qwen3-vl-max" ;;
    5) read -p "输入完整 model ID: " SELECTED_MODEL ;;
    *) SELECTED_MODEL="modelstudio/qwen3.5-plus" ;;
esac
echo -e "${GREEN}✅ 模型: $SELECTED_MODEL${NC}"
echo ""

# ============================================
# Step 3: Feishu 配置
# ============================================
echo -e "${YELLOW}Step 3/7: Feishu Bot 配置${NC}"
echo "─────────────────────────"
echo ""
read -p "已有 Feishu app? (y/N): " HAS_FEISHU
if [[ "$HAS_FEISHU" != "y" && "$HAS_FEISHU" != "Y" ]]; then
    echo ""
    echo -e "${CYAN}📖 创建 Feishu app 步骤：${NC}"
    echo "  1. 访问 https://open.feishu.cn/app"
    echo "  2. 创建企业应用"
    echo "  3. 凭证与基础信息 → 复制 App ID + App Secret"
    echo "  4. 权限管理 → 导入 im:message 权限"
    echo "  5. 版本管理 → 创建版本 → 发布"
    echo ""
    read -p "跳过 Feishu 稍后配置? (y/N): " SKIP
    if [[ "$SKIP" != "y" && "$SKIP" != "Y" ]]; then
        echo "已中止"
        exit 0
    fi
    FEISHU_APP_ID="placeholder"
    FEISHU_APP_SECRET="placeholder"
    SKIP_FEISHU=true
else
    read -p "App ID (e.g., cli_xxxxx): " FEISHU_APP_ID
    read -p "App Secret: " FEISHU_APP_SECRET
    SKIP_FEISHU=false
fi
echo ""

# ============================================
# Step 4: 群组路由（v3.3 关键特性）
# ============================================
echo -e "${YELLOW}Step 4/7: 群组路由配置（可选）${NC}"
echo "─────────────────────────"
echo ""
echo "如果要把这个 agent 绑到特定飞书群（如协作群），输入群 ID"
echo "留空跳过此步（稍后可在 openclaw.json 中配置）"
echo ""
read -p "群 chat_id (oc_xxxxx)，留空跳过: " GROUP_ID
if [ -n "$GROUP_ID" ]; then
    read -p "是否需要 @ 提及才响应? (Y/n): " REQUIRE_MENTION
    REQUIRE_MENTION=${REQUIRE_MENTION:-Y}
    if [[ "$REQUIRE_MENTION" == "Y" || "$REQUIRE_MENTION" == "y" ]]; then
        MENTION_CONFIG="true"
    else
        MENTION_CONFIG="false"
    fi
fi
echo ""

# ============================================
# Step 5: Agent 间通信
# ============================================
echo -e "${YELLOW}Step 5/7: Agent 间通信配置${NC}"
echo "─────────────────────────"
echo ""
echo "是否允许其他 agent 通过 sessions_send 联系此 agent?"
echo ""
# 列出已有 agent
EXISTING_AGENTS=$(ls -d $OPENCLAW_DIR/agents/*/ 2>/dev/null | xargs -I {} basename {} | grep -v "^$ROLE$" | tr '\n' ',' | sed 's/,$//')
if [ -n "$EXISTING_AGENTS" ]; then
    echo "已存在的 agent: $EXISTING_AGENTS"
    echo ""
fi
echo " 1) 允许所有现有 agent 通信（推荐新部署）"
echo " 2) 自定义 allow 列表"
echo " 3) 不允许（严格隔离）"
echo ""
read -p "请选择 (1-3) [1]: " COMMS_CHOICE
COMMS_CHOICE=${COMMS_CHOICE:-1}
case $COMMS_CHOICE in
    1)
        ALLOW_LIST="[$EXISTING_AGENTS]"
        ;;
    2)
        read -p "输入允许的 agent 列表（逗号分隔）: " CUSTOM_ALLOW
        ALLOW_LIST="[$CUSTOM_ALLOW]"
        ;;
    3)
        ALLOW_LIST="[]"
        ;;
esac
echo -e "${GREEN}✅ 通信配置: $ALLOW_LIST${NC}"
echo ""

# ============================================
# Step 6: 总结确认
# ============================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}📋 创建配置总结${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  Role:           ${GREEN}$ROLE${NC}"
echo -e "  Workspace:      ${CYAN}~/.openclaw/workspace_$ROLE${NC}"
echo -e "  Agent Dir:      ${CYAN}~/.openclaw/agents/$ROLE${NC}"
echo -e "  Model:          ${GREEN}$SELECTED_MODEL${NC}"
if [[ "$SKIP_FEISHU" != "true" ]]; then
    echo -e "  Feishu App:     $FEISHU_APP_ID"
else
    echo -e "  Feishu:         ${YELLOW}（占位符 - 稍后配置）${NC}"
fi
if [ -n "$GROUP_ID" ]; then
    echo -e "  群组绑定:       $GROUP_ID (requireMention=$MENTION_CONFIG)"
fi
echo -e "  通信白名单:     $ALLOW_LIST"
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""
read -p "确认创建? (y/N): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "已中止"
    exit 0
fi

# ============================================
# Step 7: 执行创建
# ============================================
echo ""
echo -e "${CYAN}🚀 开始创建...${NC}"
echo ""

# 调用主创建脚本
if [[ "$SKIP_FEISHU" == "true" ]]; then
    "$SCRIPT_DIR/create-agent.sh" \
        --role "$ROLE" \
        --feishu-app-id "$FEISHU_APP_ID" \
        --feishu-app-secret "$FEISHU_APP_SECRET" \
        --model "$SELECTED_MODEL"
else
    "$SCRIPT_DIR/create-agent.sh" \
        --role "$ROLE" \
        --feishu-app-id "$FEISHU_APP_ID" \
        --feishu-app-secret "$FEISHU_APP_SECRET" \
        --model "$SELECTED_MODEL"
fi

# 写群组路由
if [ -n "$GROUP_ID" ] && [[ "$SKIP_FEISHU" != "true" ]]; then
    echo ""
    echo -e "${CYAN}📡 配置群组路由...${NC}"
    python3 << PYEOF
import json
cfg = "$OPENCLAW_DIR/openclaw.json"
with open(cfg) as f:
    d = json.load(f)
# 添加 binding
new_binding = {
    "agentId": "$ROLE",
    "match": {
        "channel": "feishu",
        "accountId": "$ROLE-feishu-account",
        "peer": {"kind": "group", "id": "$GROUP_ID"}
    }
}
if "bindings" not in d:
    d["bindings"] = []
d["bindings"].append(new_binding)
# 添加群组配置
if "channels" not in d:
    d["channels"] = {}
if "feishu" not in d["channels"]:
    d["channels"]["feishu"] = {}
if "groups" not in d["channels"]["feishu"]:
    d["channels"]["feishu"]["groups"] = {}
d["channels"]["feishu"]["groups"]["$GROUP_ID"] = {"requireMention": "$MENTION_CONFIG" == "true"}
with open(cfg, 'w') as f:
    json.dump(d, f, indent=2, ensure_ascii=False)
print(f"✅ 群组路由已添加: $ROLE → $GROUP_ID")
PYEOF
fi

# 配置通信
if [ -n "$ALLOW_LIST" ]; then
    echo ""
    echo -e "${CYAN}🤝 配置 agent 通信...${NC}"
    python3 << PYEOF
import json
ws_cfg = "$OPENCLAW_DIR/workspace_$ROLE/openclaw.json"
try:
    with open(ws_cfg) as f:
        d = json.load(f)
except FileNotFoundError:
    d = {}
if "tools" not in d:
    d["tools"] = {}
allow = "$ALLOW_LIST".strip("[]").split(",")
allow = [a.strip() for a in allow if a.strip()]
d["tools"]["agentToAgent"] = {
    "enabled": True,
    "allow": allow + ["$ROLE"]  # 加入自己
}
d["tools"]["sessions"] = {"visibility": "all"}
os_path = "$OPENCLAW_DIR/workspace_$ROLE"
import os
os.makedirs(os_path, exist_ok=True)
with open(ws_cfg, 'w') as f:
    json.dump(d, f, indent=2, ensure_ascii=False)
print(f"✅ 通信配置完成: {allow + ['$ROLE']}")
PYEOF
fi

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Agent '$ROLE' 创建完成！${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}📋 下一步操作：${NC}"
echo ""
echo "  1. 重启 gateway:"
echo "     openclaw gateway restart"
echo ""
echo "  2. 验证配置（v3.5 新增 --all 模式）:"
echo "     bash $SCRIPT_DIR/validate-config.sh --all"
echo ""
echo "  3. 一键诊断:"
echo "     bash $SCRIPT_DIR/diagnose.sh"
echo ""
echo "  4. WebUI 切换到新 agent: $ROLE"
echo ""
echo -e "${CYAN}📚 文档资源：${NC}"
echo "  - 快速开始: $SCRIPT_DIR/../references/QUICKSTART.md"
echo "  - 模型选择: $SCRIPT_DIR/../references/model-selection-guide.md"
echo "  - 多 agent 协作: $SCRIPT_DIR/../references/multi-agent-collaboration-best-practices.md"
echo "  - 故障排查: $SCRIPT_DIR/../references/TROUBLESHOOTING.md"
echo ""
