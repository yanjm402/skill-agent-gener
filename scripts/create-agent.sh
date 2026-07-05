#!/bin/bash
# create-agent.sh - Create a new OpenClaw Agent instance
# Usage: ./create-agent.sh --role <rolename> [--feishu-app-id <appid> --feishu-app-secret <secret>] [--api-key <key>]

set -e

# Parse arguments
ROLE=""
FEISHU_APP_ID=""
FEISHU_APP_SECRET=""
API_KEY=""
OPENCLAW_DIR="$HOME/.openclaw"
SKIP_FEISHU_BIND=false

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
        --skip-feishu-bind)
            SKIP_FEISHU_BIND=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Validate required arguments
if [[ -z "$ROLE" ]]; then
    echo "Error: --role is required"
    exit 1
fi

# Validate role name format
if [[ ! "$ROLE" =~ ^[a-z0-9-]+$ ]]; then
    echo "Error: Role name must be lowercase letters, numbers, and hyphens only"
    exit 1
fi

if [[ ${#ROLE} -lt 3 || ${#ROLE} -gt 30 ]]; then
    echo "Error: Role name must be between 3 and 30 characters"
    exit 1
fi

# Set paths
WORKSPACE_DIR="$OPENCLAW_DIR/workspace_${ROLE}"
AGENT_DIR="$OPENCLAW_DIR/agents/${ROLE}"
AGENT_AGENT_DIR="$AGENT_DIR/agent"
MAIN_CONFIG="$OPENCLAW_DIR/openclaw.json"
MAIN_WORKSPACE="$OPENCLAW_DIR/workspace"

# Pre-compute variables to avoid expansion issues
ROLE_DISPLAY="${ROLE//-/ }"
CREATION_DATE=$(date +%Y-%m-%d)
TODAY=$(date +%Y-%m-%d)
FEISHU_INFO="${FEISHU_APP_ID:-(not configured)}"

echo "🔧 Creating new OpenClaw Agent: $ROLE"
echo ""

# Check if workspace already exists
if [[ -d "$WORKSPACE_DIR" ]]; then
    echo "⚠️  Warning: Workspace already exists: $WORKSPACE_DIR"
    read -p "Do you want to overwrite? (y/N): " confirm
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "Aborted."
        exit 0
    fi
    rm -rf "$WORKSPACE_DIR"
fi

# Check if agent directory already exists
if [[ -d "$AGENT_DIR" ]]; then
    echo "⚠️  Warning: Agent directory already exists: $AGENT_DIR"
    read -p "Do you want to overwrite? (y/N): " confirm
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "Aborted."
        exit 0
    fi
    rm -rf "$AGENT_DIR"
fi

# Create directory structure
echo "📁 Creating directory structure..."
mkdir -p "$WORKSPACE_DIR/memory"
mkdir -p "$AGENT_AGENT_DIR"
mkdir -p "$AGENT_DIR/sessions"

# Copy base workspace files
echo "📋 Copying base workspace files..."
for file in AGENTS.md SOUL.md USER.md TOOLS.md HEARTBEAT.md; do
    if [[ -f "$MAIN_WORKSPACE/$file" ]]; then
        cp "$MAIN_WORKSPACE/$file" "$WORKSPACE_DIR/$file"
    fi
done

# Copy MEMORY.md if exists
if [[ -f "$MAIN_WORKSPACE/MEMORY.md" ]]; then
    cp "$MAIN_WORKSPACE/MEMORY.md" "$WORKSPACE_DIR/MEMORY.md"
fi

# Create workspace openclaw.json
echo "⚙️  Creating workspace configuration..."
cat > "$WORKSPACE_DIR/openclaw.json" << OPENCLAW_JSON
{
  "agentId": "$ROLE",
  "workspace": "$WORKSPACE_DIR",
  "model": {
    "primary": "modelstudio/qwen3.5-plus"
  }
}
OPENCLAW_JSON

# Get API key from main agent if not provided
if [[ -z "$API_KEY" ]]; then
    MAIN_AUTH_PROFILES="$OPENCLAW_DIR/agents/main/agent/auth-profiles.json"
    if [[ -f "$MAIN_AUTH_PROFILES" ]]; then
        API_KEY=$(cat "$MAIN_AUTH_PROFILES" | grep -o '"key": "[^"]*"' | head -1 | cut -d'"' -f4)
    fi
fi

if [[ -z "$API_KEY" ]]; then
    echo "⚠️  Warning: Could not find API key. You may need to set it manually."
    API_KEY="sk-your-api-key-here"
fi

# Create auth-profiles.json
echo "🔐 Creating authentication profiles..."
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

# Copy models.json from main agent
MAIN_MODELS="$OPENCLAW_DIR/agents/main/agent/models.json"
if [[ -f "$MAIN_MODELS" ]]; then
    cp "$MAIN_MODELS" "$AGENT_AGENT_DIR/models.json"
fi

# Create MEMORY.md using printf to avoid variable expansion issues
echo "📝 Creating memory files..."
printf '%s\n' \
  "# Long-Term Memory - ${ROLE_DISPLAY}" \
  "" \
  "_Curated memories for this agent_" \
  "" \
  "## Agent Info" \
  "- Role: ${ROLE}" \
  "- Created: ${CREATION_DATE}" \
  "- Feishu App ID: ${FEISHU_INFO}" \
  "" \
  "## Notes" \
  "- Initial setup complete" \
  > "$WORKSPACE_DIR/MEMORY.md"

# Create initial daily memory file
printf '%s\n' \
  "# ${TODAY}" \
  "" \
  "## Agent Creation" \
  "- Agent '${ROLE}' created on ${CREATION_DATE}" \
  "- Feishu App ID: ${FEISHU_INFO}" \
  "- Workspace: ${WORKSPACE_DIR}" \
  "" \
  "## Notes" \
  "- Initial setup complete" \
  "- Ready for first interaction" \
  > "$WORKSPACE_DIR/memory/${TODAY}.md"

# Update IDENTITY.md using printf to guarantee variable expansion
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
  "_Feishu App: ${FEISHU_INFO}_" \
  > "$WORKSPACE_DIR/IDENTITY.md"

# Use OpenClaw CLI to add the agent
echo ""
echo "📝 Registering agent using OpenClaw CLI..."
openclaw agents add "$ROLE" --workspace "$WORKSPACE_DIR" --agent-dir "$AGENT_DIR" --non-interactive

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

echo ""
echo "✅ Agent creation complete!"
echo ""
echo "📊 Summary:"
echo "   Role: $ROLE"
echo "   Workspace: $WORKSPACE_DIR"
echo "   Agent Dir: $AGENT_DIR"
if [[ -n "$FEISHU_APP_ID" && "$SKIP_FEISHU_BIND" != "true" ]]; then
    echo "   Feishu App ID: $FEISHU_APP_ID"
    echo ""
    echo "⚠️  Note: Feishu credentials need to be configured in ~/.openclaw/openclaw.json"
    echo "   For multiple agents with different Feishu apps, configure separate channel instances."
fi
echo ""
echo "🚀 Next steps:"
echo "   1. Bind Feishu channel (if needed):"
echo "      openclaw agents bind --agent $ROLE --bind feishu"
echo ""
echo "   2. Restart Gateway: openclaw gateway restart"
echo ""
echo "   3. Open WebUI and select agent: $ROLE"
echo ""
echo "   4. Test by sending a message"
echo ""
echo "📝 To validate: scripts/validate-agent.sh --role $ROLE"
