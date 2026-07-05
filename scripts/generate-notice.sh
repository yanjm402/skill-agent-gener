#!/bin/bash
# generate-notice.sh - Generate user notification for created agents
# Usage: ./generate-notice.sh [--output <file>]

OPENCLAW_DIR="$HOME/.openclaw"
OUTPUT_FILE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Find all agent workspaces
AGENT_WORKSPACES=()
for dir in "$OPENCLAW_DIR"/workspace_*; do
    if [[ -d "$dir" ]]; then
        # Extract role name from workspace name
        role=$(basename "$dir" | sed 's/workspace_//')
        if [[ -n "$role" ]]; then
            AGENT_WORKSPACES+=("$role")
        fi
    fi
done

if [[ ${#AGENT_WORKSPACES[@]} -eq 0 ]]; then
    echo "❌ No agent workspaces found."
    exit 1
fi

# Generate the notice
generate_notice() {
    cat << NOTICE_HEADER
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🎉 新 Agent 创建成功通知
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

您好！

以下 Agent 已创建完成，并为每个 Agent 配置了独立的飞书应用。
现在需要您提供每个 Agent 对应的飞书应用账号，我来帮您自动完成飞书应用绑定。

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 已创建的 Agent 列表
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

NOTICE_HEADER

    # List all agents
    for role in "${AGENT_WORKSPACES[@]}"; do
        role_display="${role//-/ }"
        workspace="$OPENCLAW_DIR/workspace_${role}"
        
        # Try to get Feishu App ID from memory if exists
        feishu_app_id=""
        if [[ -f "$workspace/MEMORY.md" ]]; then
            feishu_app_id=$(grep "Feishu App ID:" "$workspace/MEMORY.md" 2>/dev/null | head -1 | cut -d':' -f2 | xargs)
        fi
        
        if [[ -n "$feishu_app_id" && "$feishu_app_id" != "(not configured)" ]]; then
            echo "  🤖 Agent 名称：${role_display}"
            echo "     📁 角色标识：${role}"
            echo "     📂 工作区：${workspace}"
            echo "     📱 飞书 AppID：${feishu_app_id}"
            echo ""
        else
            echo "  🤖 Agent 名称：${role_display}"
            echo "     📁 角色标识：${role}"
            echo "     📂 工作区：${workspace}"
            echo "     📱 飞书应用：待配置"
            echo ""
        fi
    done

    cat << NOTICE_MIDDLE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📱 需要您提供飞书应用凭证
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

请您提供每个 Agent 对应的飞书应用信息：

NOTICE_MIDDLE

    # Generate request for each agent
    for role in "${AGENT_WORKSPACES[@]}"; do
        role_display="${role//-/ }"
        echo "  📌 ${role_display} 飞书应用 AppID：________________"
        echo "  🔑 ${role_display} 飞书应用 AppSecret：________________"
        echo ""
    done

    cat << NOTICE_FOOTER
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📖 如何创建飞书应用？
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. 访问飞书开放平台：https://open.feishu.cn/
2. 点击"创建企业应用"
3. 填写应用信息（应用名称建议与 Agent 名称对应）
4. 在"凭证与基础信息"页面获取 AppID 和 AppSecret
5. 发布应用
6. 将 AppID 和 AppSecret 按上述格式提供给我

或者参考文档：~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/references/feishu-setup.md

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
⚙️ 示例格式
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

您可以按以下格式回复：

  customer-service 飞书应用 AppID: cli_cs1234567890
  customer-service 飞书应用 AppSecret: <your-app-secret>

  coding-assistant 飞书应用 AppID: cli_code12345678
  coding-assistant 飞书应用 AppSecret: <your-app-secret>

  research-helper 飞书应用 AppID: cli_res123456789
  research-helper 飞书应用 AppSecret: <your-app-secret>

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

收到您的信息后，我会自动帮您完成所有 Agent 的飞书应用绑定！

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
NOTICE_FOOTER
}

# Output the notice
if [[ -n "$OUTPUT_FILE" ]]; then
    generate_notice > "$OUTPUT_FILE"
    echo "✅ Notice saved to: $OUTPUT_FILE"
else
    generate_notice
fi
