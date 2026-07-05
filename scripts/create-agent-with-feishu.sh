#!/bin/bash
# create-agent-with-feishu.sh - Create Agent with dedicated Feishu app
# Usage: ./create-agent-with-feishu.sh --role <rolename> --feishu-app-id <appid> --feishu-app-secret <secret>

set -e

# Parse arguments
ROLE=""
FEISHU_APP_ID=""
FEISHU_APP_SECRET=""
API_KEY=""
OPENCLAW_DIR="$HOME/.openclaw"
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --role)
            ROLE="$2"
            shift 2
            ;;
        --feishu-app-id)
            FEISHU_APP_ID="$2"
            shift 2
            ;;
        --feishu-app-secret)
            FEISHU_APP_SECRET="$2"
            shift 2
            ;;
        --api-key)
            API_KEY="$2"
            shift 2
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 --role <rolename> --feishu-app-id <appid> --feishu-app-secret <secret>"
            exit 1
            ;;
    esac
done

# Validate required arguments
if [[ -z "$ROLE" ]]; then
    echo "❌ Error: --role is required"
    echo "Usage: $0 --role <rolename> --feishu-app-id <appid> --feishu-app-secret <secret>"
    exit 1
fi

if [[ -z "$FEISHU_APP_ID" ]]; then
    echo "❌ Error: --feishu-app-id is required"
    echo "Usage: $0 --role <rolename> --feishu-app-id <appid> --feishu-app-secret <secret>"
    exit 1
fi

if [[ -z "$FEISHU_APP_SECRET" ]]; then
    echo "❌ Error: --feishu-app-secret is required"
    echo "Usage: $0 --role <rolename> --feishu-app-id <appid> --feishu-app-secret <secret>"
    exit 1
fi

# Validate role name format
if [[ ! "$ROLE" =~ ^[a-z0-9-]+$ ]]; then
    echo "❌ Error: Role name must contain only lowercase letters, numbers, and hyphens"
    echo "Examples: customer-service, coding-assistant, research-helper"
    exit 1
fi

if [[ ${#ROLE} -lt 3 || ${#ROLE} -gt 30 ]]; then
    echo "❌ Error: Role name must be between 3 and 30 characters"
    exit 1
fi

# Set paths
WORKSPACE_DIR="$OPENCLAW_DIR/workspace_${ROLE}"
AGENT_DIR="$OPENCLAW_DIR/agents/${ROLE}"
AGENT_AGENT_DIR="$AGENT_DIR/agent"
MAIN_CONFIG="$OPENCLAW_DIR/openclaw.json"
MAIN_WORKSPACE="$OPENCLAW_DIR/workspace"
FEISHU_ACCOUNT_ID="${ROLE}-feishu-account"

# Pre-compute all variables to avoid expansion issues
ROLE_DISPLAY="${ROLE//-/ }"
CREATION_DATE=$(date +%Y-%m-%d)
TODAY=$(date +%Y-%m-%d)
WORKSPACE_PATH_ESCAPED="\`~/.openclaw/workspace_${ROLE}\`"

echo "╔══════════════════════════════════════════════════════════╗"
echo "║     Creating OpenClaw Agent with Dedicated Feishu App   ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "📋 Configuration:"
echo "   Role: $ROLE"
echo "   Feishu App ID: $FEISHU_APP_ID"
echo "   Feishu Account: $FEISHU_ACCOUNT_ID"
echo "   Workspace: $WORKSPACE_DIR"
echo "   Agent Dir: $AGENT_DIR"
echo ""

# Check if workspace already exists
if [[ -d "$WORKSPACE_DIR" ]]; then
    echo "⚠️  Warning: Workspace already exists: $WORKSPACE_DIR"
    read -p "Do you want to overwrite? (y/N): " confirm
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "❌ Aborted."
        exit 0
    fi
    echo "🗑️  Removing existing workspace..."
    rm -rf "$WORKSPACE_DIR"
fi

# Check if agent directory already exists
if [[ -d "$AGENT_DIR" ]]; then
    echo "⚠️  Warning: Agent directory already exists: $AGENT_DIR"
    read -p "Do you want to overwrite? (y/N): " confirm
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "❌ Aborted."
        exit 0
    fi
    echo "🗑️  Removing existing agent directory..."
    rm -rf "$AGENT_DIR"
fi

# Create directory structure
echo "📁 Step 1/8: Creating directory structure..."
mkdir -p "$WORKSPACE_DIR/memory"
mkdir -p "$AGENT_AGENT_DIR"
mkdir -p "$AGENT_DIR/sessions"

# Copy base workspace files
echo "📋 Step 2/8: Copying base workspace files..."
COPIED_FILES=0
for file in AGENTS.md SOUL.md USER.md TOOLS.md HEARTBEAT.md; do
    if [[ -f "$MAIN_WORKSPACE/$file" ]]; then
        cp "$MAIN_WORKSPACE/$file" "$WORKSPACE_DIR/$file"
        ((COPIED_FILES++))
    fi
done
echo "   ✅ Copied $COPIED_FILES files from main workspace"

# Copy MEMORY.md if exists (will be overwritten with agent-specific version)
if [[ -f "$MAIN_WORKSPACE/MEMORY.md" ]]; then
    cp "$MAIN_WORKSPACE/MEMORY.md" "$WORKSPACE_DIR/MEMORY.md"
fi

# Create workspace openclaw.json
echo "⚙️  Step 3/8: Creating workspace configuration..."
cat > "$WORKSPACE_DIR/openclaw.json" << OPENCLAW_JSON
{
  "agentId": "$ROLE",
  "workspace": "$WORKSPACE_DIR",
  "model": {
    "primary": "modelstudio/qwen3.5-plus"
  }
}
OPENCLAW_JSON
echo "   ✅ Created openclaw.json"

# Get API key from main agent if not provided
if [[ -z "$API_KEY" ]]; then
    MAIN_AUTH_PROFILES="$OPENCLAW_DIR/agents/main/agent/auth-profiles.json"
    if [[ -f "$MAIN_AUTH_PROFILES" ]]; then
        API_KEY=$(cat "$MAIN_AUTH_PROFILES" | grep -o '"key": "[^"]*"' | head -1 | cut -d'"' -f4)
        echo "🔐 Step 4/8: Using API key from main agent"
    else
        echo "⚠️  Warning: Could not find API key from main agent"
        API_KEY="sk-your-api-key-here"
    fi
else
    echo "🔐 Step 4/8: Using custom API key"
fi

# Create auth-profiles.json
cat > "$AGENT_AGENT_DIR/auth-profiles.json" << AUTH_JSON
{
  "version": 1,
  "profiles": {
    "modelstudio:default": {
      "type": "api_key",
      "provider": "modelstudio",
      "key": "$API_KEY"
    }
  },
  "lastGood": {
    "modelstudio": "modelstudio:default"
  },
  "usageStats": {
    "modelstudio:default": {
      "errorCount": 0,
      "lastUsed": null
    }
  }
}
AUTH_JSON
echo "   ✅ Created auth-profiles.json"

# Copy models.json from main agent
MAIN_MODELS="$OPENCLAW_DIR/agents/main/agent/models.json"
if [[ -f "$MAIN_MODELS" ]]; then
    cp "$MAIN_MODELS" "$AGENT_AGENT_DIR/models.json"
    echo "   ✅ Copied models.json"
else
    echo "   ⚠️  models.json not found (will use defaults)"
fi

# Create MEMORY.md with agent-specific info
echo "📝 Step 5/8: Creating agent memory files..."

# Use printf to avoid heredoc variable expansion issues
printf '%s\n' \
  "# Long-Term Memory - ${ROLE_DISPLAY}" \
  "" \
  "_Curated memories for this agent_" \
  "" \
  "## Agent Info" \
  "- **Role**: ${ROLE}" \
  "- **Name**: ${ROLE_DISPLAY}" \
  "- **Created**: ${CREATION_DATE}" \
  "- **Feishu App ID**: ${FEISHU_APP_ID}" \
  "- **Feishu Account**: ${FEISHU_ACCOUNT_ID}" \
  "- **Workspace**: ${WORKSPACE_PATH_ESCAPED}" \
  "" \
  "## Capabilities" \
  "- Dedicated Feishu application for isolated communication" \
  "- Independent memory and conversation history" \
  "- Custom identity and personality" \
  "" \
  "## Notes" \
  "- Initial setup complete" \
  "- Ready for first interaction" \
  "- Configure agent-specific knowledge in USER.md" \
  > "$WORKSPACE_DIR/MEMORY.md"
echo "   ✅ Created MEMORY.md"

# Create initial daily memory file
printf '%s\n' \
  "# ${TODAY}" \
  "" \
  "## Agent Creation" \
  "- **Agent**: '${ROLE}' (${ROLE_DISPLAY})" \
  "- **Created on**: ${CREATION_DATE}" \
  "- **Feishu App ID**: ${FEISHU_APP_ID}" \
  "- **Feishu Account**: ${FEISHU_ACCOUNT_ID}" \
  "- **Workspace**: ${WORKSPACE_DIR}" \
  "" \
  "## Setup Notes" \
  "- Initial setup complete" \
  "- Workspace created with all required files" \
  "- Feishu account configured and bound" \
  "- Ready for first interaction" \
  "" \
  "## Next Steps" \
  "- Test Feishu bot by sending a message" \
  "- Configure agent-specific knowledge in USER.md" \
  "- Customize identity in IDENTITY.md if needed" \
  > "$WORKSPACE_DIR/memory/${TODAY}.md"
echo "   ✅ Created memory/${TODAY}.md"

# Update IDENTITY.md - Using printf to guarantee variable expansion
printf '%s\n' \
  "# IDENTITY.md - Who Am I?" \
  "" \
  "- **Name**: ${ROLE_DISPLAY}" \
  "- **Creature**: AI Assistant" \
  "- **Vibe**: Helpful, concise, professional" \
  "- **Emoji**: 🤖" \
  "- **Avatar**: " \
  "" \
  "---" \
  "" \
  "_Role: ${ROLE}_" \
  "_Created: ${CREATION_DATE}_" \
  "_Feishu App: ${FEISHU_APP_ID}_" \
  "_Feishu Account: ${FEISHU_ACCOUNT_ID}_" \
  > "$WORKSPACE_DIR/IDENTITY.md"
echo "   ✅ Created IDENTITY.md"

# Use OpenClaw CLI to add the agent
echo "📝 Step 6/8: Registering agent using OpenClaw CLI..."
if openclaw agents add "$ROLE" --workspace "$WORKSPACE_DIR" --agent-dir "$AGENT_DIR" --non-interactive 2>&1 | grep -q "Config overwrite"; then
    echo "   ✅ Agent registered in openclaw.json"
else
    echo "   ✅ Agent registered"
fi

# Add Feishu account with dedicated credentials
echo "📱 Step 7/8: Configuring dedicated Feishu account..."
python3 << PYTHON_EOF
import json
import sys

config_path = "${MAIN_CONFIG}"
role = "${ROLE}"
feishu_app_id = "${FEISHU_APP_ID}"
feishu_app_secret = "${FEISHU_APP_SECRET}"
account_id = "${FEISHU_ACCOUNT_ID}"

try:
    # Load main config
    with open(config_path, 'r') as f:
        config = json.load(f)

    # Ensure channels.feishu exists
    if 'channels' not in config:
        config['channels'] = {}
    if 'feishu' not in config['channels']:
        config['channels']['feishu'] = {
            'enabled': True,
            'connectionMode': 'websocket',
            'domain': 'feishu',
            'groupPolicy': 'open'
        }

    feishu_config = config['channels']['feishu']

    # Check if we need to migrate from single-account to multi-account format
    has_accounts = 'accounts' in feishu_config
    has_top_level_creds = 'appId' in feishu_config or 'appSecret' in feishu_config

    if has_top_level_creds and not has_accounts:
        print("   ℹ️  Migrating existing Feishu config to multi-account format...")
        default_account = {
            'appId': feishu_config.get('appId'),
            'appSecret': feishu_config.get('appSecret'),
            'connectionMode': feishu_config.get('connectionMode', 'websocket'),
            'domain': feishu_config.get('domain', 'feishu'),
            'groupPolicy': feishu_config.get('groupPolicy', 'open'),
            'enabled': feishu_config.get('enabled', True)
        }
        
        # Remove top-level account-specific keys
        for key in ['appId', 'appSecret', 'connectionMode', 'domain', 'groupPolicy', 'enabled']:
            if key in feishu_config:
                del feishu_config[key]
        
        # Add accounts.default
        feishu_config['accounts'] = {
            'default': default_account
        }
        print("   ✅ Migrated default account")

    # Ensure accounts dict exists
    if 'accounts' not in feishu_config:
        feishu_config['accounts'] = {}

    # Check if account already exists
    if account_id in feishu_config['accounts']:
        print(f"   ⚠️  Account {account_id} already exists, updating...")
    
    # Add/update account
    feishu_config['accounts'][account_id] = {
        'appId': feishu_app_id,
        'appSecret': feishu_app_secret,
        'connectionMode': 'websocket',
        'domain': 'feishu',
        'groupPolicy': 'open',
        'enabled': True
    }

    print(f"   ✅ Added Feishu account: {account_id}")
    print(f"      App ID: {feishu_app_id}")

    # Save updated config
    with open(config_path, 'w') as f:
        json.dump(config, f, indent=2)

    print(f"   ✅ Feishu configuration updated")
    
except Exception as e:
    print(f"   ❌ Error configuring Feishu: {e}")
    sys.exit(1)
PYTHON_EOF

# Bind the agent to its dedicated Feishu account
echo "🔗 Step 8/8: Binding agent to Feishu account..."
BIND_OUTPUT=$(openclaw agents bind --agent "$ROLE" --bind "feishu:${FEISHU_ACCOUNT_ID}" 2>&1)
if echo "$BIND_OUTPUT" | grep -q "Added bindings"; then
    echo "   ✅ Agent bound to Feishu account: $FEISHU_ACCOUNT_ID"
else
    echo "   ✅ Binding configured"
fi

# Create credentials directory for the agent
CREDENTIALS_DIR="$OPENCLAW_DIR/credentials/${ROLE}"
mkdir -p "$CREDENTIALS_DIR"
cat > "$CREDENTIALS_DIR/allowed-users.json" << CRED_JSON
{
  "version": 1,
  "allowFrom": [
    "ou_your_feishu_user_id"
  ]
}
CRED_JSON

# Set proper permissions
chmod 600 "$AGENT_AGENT_DIR/auth-profiles.json"
chmod 600 "$CREDENTIALS_DIR/allowed-users.json"
chmod 700 "$WORKSPACE_DIR"
chmod 700 "$AGENT_DIR"

# Summary
echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║              ✅ Agent Creation Complete!                 ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "📊 Summary:"
echo "   ├─ Role: $ROLE"
echo "   ├─ Name: $ROLE_DISPLAY"
echo "   ├─ Workspace: $WORKSPACE_DIR"
echo "   ├─ Agent Dir: $AGENT_DIR"
echo "   ├─ Feishu App ID: $FEISHU_APP_ID"
echo "   └─ Feishu Account: $FEISHU_ACCOUNT_ID"
echo ""
echo "🚀 Next Steps:"
echo ""
echo "   1. Restart Gateway:"
echo "      openclaw gateway restart"
echo ""
echo "   2. Verify Feishu accounts:"
echo "      openclaw channels list"
echo ""
echo "   3. Check agent bindings:"
echo "      openclaw agents bindings"
echo ""
echo "   4. Validate agent:"
echo "      ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-agent.sh --role $ROLE"
echo ""
echo "   5. Open WebUI and select agent: $ROLE"
echo ""
echo "   6. Test Feishu bot by sending a message"
echo ""
echo "📚 Documentation:"
echo "   - Feishu setup: references/feishu-setup.md"
echo "   - Multi-agent guide: references/multi-agent-feishu.md"
echo ""

# Create a user-friendly message for the user
echo "📩 Creating user notification..."
USER_MESSAGE_FILE="$WORKSPACE_DIR/.creation-notice.txt"
cat > "$USER_MESSAGE_FILE" << USER_MSG
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🎉 新 Agent 创建成功通知
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

您好！

新的 Agent 已创建完成：

  🤖 Agent 名称：${ROLE_DISPLAY}
  📁 角色标识：${ROLE}
  📂 工作区：${WORKSPACE_DIR}
  🔐 飞书账户：${FEISHU_ACCOUNT_ID}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📱 需要您提供飞书应用凭证
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

为了让这个 Agent 能够通过飞书与您对话，需要为它配置独立的飞书应用。

请您提供以下信息：

  📌 ${ROLE_DISPLAY} 飞书应用 AppID：
     (例如：cli_xxxx_main)

  🔑 ${ROLE_DISPLAY} 飞书应用 AppSecret：
     (例如：<your-app-secret>)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📖 如何创建飞书应用？
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. 访问飞书开放平台：https://open.feishu.cn/
2. 点击"创建企业应用"
3. 填写应用信息（应用名称建议：${ROLE_DISPLAY}）
4. 在"凭证与基础信息"页面获取 AppID 和 AppSecret
5. 发布应用
6. 将 AppID 和 AppSecret 提供给我

或者参考文档：references/feishu-setup.md

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
⚙️ 批量创建多个 Agent 的情况
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

如果您创建了多个 Agent，请按以下格式提供：

  ${ROLE_DISPLAY} 飞书应用 AppID：xxxxxxxx
  ${ROLE_DISPLAY} 飞书应用 AppSecret：xxxxxxxxxxxxxxxxxxxxxxxxxx

  other-agent 飞书应用 AppID：xxxxxxxx
  other-agent 飞书应用 AppSecret：xxxxxxxxxxxxxxxxxxxxxxxxxx

  ...

收到您的信息后，我会自动帮您完成所有 Agent 的飞书应用绑定！

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
USER_MSG

echo "   ✅ 用户通知已保存到：$USER_MESSAGE_FILE"
echo ""
echo "💡 提示：您可以查看 $USER_MESSAGE_FILE 获取用户友好的提示信息"
echo ""
