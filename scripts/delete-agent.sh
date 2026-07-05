#!/bin/bash
# delete-agent.sh - Safely remove an OpenClaw Agent and clean up configurations
# Usage: ./delete-agent.sh --role <rolename> [--dry-run] [--backup]
# Version: 3.0

set -e

ROLE=""
OPENCLAW_DIR="$HOME/.openclaw"
DRY_RUN=false
BACKUP=true
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --role)
            ROLE="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --no-backup)
            BACKUP=false
            shift
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 --role <rolename> [--dry-run] [--backup]"
            exit 1
            ;;
    esac
done

if [[ -z "$ROLE" ]]; then
    echo "❌ Error: --role is required"
    echo "Usage: $0 --role <rolename> [--dry-run] [--backup]"
    exit 1
fi

# Protect main agent
if [[ "$ROLE" == "main" ]]; then
    echo "❌ Error: Cannot delete the main agent"
    exit 1
fi

# Set paths
WORKSPACE_DIR="$OPENCLAW_DIR/workspace_${ROLE}"
AGENT_DIR="$OPENCLAW_DIR/agents/${ROLE}"
MAIN_CONFIG="$OPENCLAW_DIR/openclaw.json"
FEISHU_ACCOUNT_ID="${ROLE}-feishu-account"
CREDENTIALS_DIR="$OPENCLAW_DIR/credentials/${ROLE}"
BACKUP_DIR="$OPENCLAW_DIR/.backups/${ROLE}-$(date +%Y%m%d-%H%M%S)"

echo "╔══════════════════════════════════════════════════════════╗"
echo "║           Delete Agent: $ROLE"
if [[ "$DRY_RUN" == "true" ]]; then
    echo "║              (DRY RUN - No changes made)"
fi
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# Check what exists
echo "🔍 Checking existing resources..."
echo ""

ITEMS_TO_DELETE=()
ITEMS_TO_UPDATE=()

# Check workspace
if [[ -d "$WORKSPACE_DIR" ]]; then
    ITEMS_TO_DELETE+=("Workspace: $WORKSPACE_DIR")
    echo "  ✅ Workspace exists"
else
    echo "  ℹ️  Workspace not found (skipping)"
fi

# Check agent directory
if [[ -d "$AGENT_DIR" ]]; then
    ITEMS_TO_DELETE+=("Agent directory: $AGENT_DIR")
    echo "  ✅ Agent directory exists"
else
    echo "  ℹ️  Agent directory not found (skipping)"
fi

# Check credentials
if [[ -d "$CREDENTIALS_DIR" ]]; then
    ITEMS_TO_DELETE+=("Credentials: $CREDENTIALS_DIR")
    echo "  ✅ Credentials directory exists"
else
    echo "  ℹ️  Credentials directory not found (skipping)"
fi

# Check Feishu account in config
if [[ -f "$MAIN_CONFIG" ]]; then
    ACCOUNT_EXISTS=$(python3 << PYTHON_EOF
import json
try:
    with open("$MAIN_CONFIG", 'r') as f:
        config = json.load(f)
    accounts = config.get('channels', {}).get('feishu', {}).get('accounts', {})
    if "$FEISHU_ACCOUNT_ID" in accounts:
        print("yes")
    else:
        print("no")
except:
    print("no")
PYTHON_EOF
)
    if [[ "$ACCOUNT_EXISTS" == "yes" ]]; then
        ITEMS_TO_UPDATE+=("Remove Feishu account: $FEISHU_ACCOUNT_ID from $MAIN_CONFIG")
        echo "  ✅ Feishu account configured"
    else
        echo "  ℹ️  Feishu account not found (skipping)"
    fi
    
    # Check bindings
    BINDING_EXISTS=$(python3 << PYTHON_EOF
import json
try:
    with open("$MAIN_CONFIG", 'r') as f:
        config = json.load(f)
    bindings = config.get('bindings', [])
    for binding in bindings:
        if binding.get('agentId') == "$ROLE":
            print("yes")
            break
    else:
        print("no")
except:
    print("no")
PYTHON_EOF
)
    if [[ "$BINDING_EXISTS" == "yes" ]]; then
        ITEMS_TO_UPDATE+=("Remove binding for agent: $ROLE from $MAIN_CONFIG")
        echo "  ✅ Agent binding configured"
    else
        echo "  ℹ️  Agent binding not found (skipping)"
    fi
    
    # Check agent registration
    AGENT_REGISTERED=$(python3 << PYTHON_EOF
import json
try:
    with open("$MAIN_CONFIG", 'r') as f:
        config = json.load(f)
    agents_list = config.get('agents', {}).get('list', [])
    for agent in agents_list:
        if agent.get('id') == "$ROLE":
            print("yes")
            break
    else:
        print("no")
except:
    print("no")
PYTHON_EOF
)
    if [[ "$AGENT_REGISTERED" == "yes" ]]; then
        ITEMS_TO_UPDATE+=("Remove agent registration: $ROLE from $MAIN_CONFIG")
        echo "  ✅ Agent registered in config"
    else
        echo "  ℹ️  Agent not registered (skipping)"
    fi
fi

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "📋 Summary of Actions"
echo "═══════════════════════════════════════════════════════════"

if [[ ${#ITEMS_TO_DELETE[@]} -eq 0 && ${#ITEMS_TO_UPDATE[@]} -eq 0 ]]; then
    echo ""
    echo "ℹ️  No resources found for agent '$ROLE'. Nothing to delete."
    echo ""
    exit 0
fi

echo ""
echo "🗑️  Items to DELETE:"
for item in "${ITEMS_TO_DELETE[@]}"; do
    echo "   - $item"
done

echo ""
echo "⚙️  Items to UPDATE:"
for item in "${ITEMS_TO_UPDATE[@]}"; do
    echo "   - $item"
done

echo ""
echo "═══════════════════════════════════════════════════════════"

# Dry run - stop here
if [[ "$DRY_RUN" == "true" ]]; then
    echo ""
    echo "ℹ️  DRY RUN complete. No changes were made."
    echo ""
    echo "To proceed with deletion, run without --dry-run:"
    echo "   $0 --role $ROLE"
    echo ""
    exit 0
fi

# Confirmation
echo ""
read -p "⚠️  Are you sure you want to delete agent '$ROLE'? (type 'yes' to confirm): " confirm
if [[ "$confirm" != "yes" ]]; then
    echo "❌ Aborted."
    exit 0
fi

# Create backup if requested
if [[ "$BACKUP" == "true" ]]; then
    echo ""
    echo "💾 Step 1/5: Creating backup..."
    mkdir -p "$BACKUP_DIR"
    
    if [[ -d "$WORKSPACE_DIR" ]]; then
        cp -r "$WORKSPACE_DIR" "$BACKUP_DIR/workspace" 2>/dev/null || true
        echo "   ✅ Backed up workspace"
    fi
    
    if [[ -d "$AGENT_DIR" ]]; then
        cp -r "$AGENT_DIR" "$BACKUP_DIR/agent" 2>/dev/null || true
        echo "   ✅ Backed up agent directory"
    fi
    
    if [[ -f "$MAIN_CONFIG" ]]; then
        cp "$MAIN_CONFIG" "$BACKUP_DIR/openclaw.json"
        echo "   ✅ Backed up main config"
    fi
    
    echo "   Backup saved to: $BACKUP_DIR"
else
    echo ""
    echo "💾 Step 1/5: Skipping backup (--no-backup specified)"
fi

# Delete workspace
echo ""
echo "🗑️  Step 2/5: Deleting workspace..."
if [[ -d "$WORKSPACE_DIR" ]]; then
    rm -rf "$WORKSPACE_DIR"
    echo "   ✅ Deleted: $WORKSPACE_DIR"
else
    echo "   ℹ️  Skipped (not found)"
fi

# Delete agent directory
echo ""
echo "🗑️  Step 3/5: Deleting agent directory..."
if [[ -d "$AGENT_DIR" ]]; then
    rm -rf "$AGENT_DIR"
    echo "   ✅ Deleted: $AGENT_DIR"
else
    echo "   ℹ️  Skipped (not found)"
fi

# Delete credentials
echo ""
echo "🗑️  Step 4/5: Deleting credentials..."
if [[ -d "$CREDENTIALS_DIR" ]]; then
    rm -rf "$CREDENTIALS_DIR"
    echo "   ✅ Deleted: $CREDENTIALS_DIR"
else
    echo "   ℹ️  Skipped (not found)"
fi

# Update main config
echo ""
echo "⚙️  Step 5/5: Updating main configuration..."
if [[ -f "$MAIN_CONFIG" ]]; then
    python3 << PYTHON_EOF
import json
import sys

config_path = "$MAIN_CONFIG"
role = "$ROLE"
account_id = "$FEISHU_ACCOUNT_ID"

try:
    with open(config_path, 'r') as f:
        config = json.load(f)
    
    modified = False
    
    # Remove Feishu account
    if 'channels' in config and 'feishu' in config['channels']:
        accounts = config['channels']['feishu'].get('accounts', {})
        if account_id in accounts:
            del accounts[account_id]
            print(f"   ✅ Removed Feishu account: {account_id}")
            modified = True
    
    # Remove bindings for this agent
    if 'bindings' in config:
        original_count = len(config['bindings'])
        config['bindings'] = [b for b in config['bindings'] if b.get('agentId') != role]
        if len(config['bindings']) < original_count:
            print(f"   ✅ Removed binding for agent: {role}")
            modified = True
    
    # Remove agent from list
    if 'agents' in config and 'list' in config['agents']:
        original_count = len(config['agents']['list'])
        config['agents']['list'] = [a for a in config['agents']['list'] if a.get('id') != role]
        if len(config['agents']['list']) < original_count:
            print(f"   ✅ Removed agent registration: {role}")
            modified = True
    
    if modified:
        with open(config_path, 'w') as f:
            json.dump(config, f, indent=2)
        print("   ✅ Configuration updated")
    else:
        print("   ℹ️  No changes needed")
    
except Exception as e:
    print(f"   ❌ Error updating config: {e}")
    sys.exit(1)
PYTHON_EOF
else
    echo "   ℹ️  Skipped (config not found)"
fi

# Summary
echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║              ✅ Agent Deletion Complete!                 ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "📊 Summary:"
echo "   ├─ Agent: $ROLE"
if [[ "$BACKUP" == "true" ]]; then
    echo "   ├─ Backup: $BACKUP_DIR"
fi
echo "   └─ Status: Successfully deleted"
echo ""
echo "🚀 Next Steps:"
echo ""
echo "   1. Restart Gateway to apply changes:"
echo "      openclaw gateway restart"
echo ""
echo "   2. Verify deletion:"
echo "      openclaw agents list"
echo "      openclaw agents bindings"
echo ""
if [[ "$BACKUP" == "true" ]]; then
    echo "   3. Restore from backup (if needed):"
    echo "      cp -r $BACKUP_DIR/workspace $WORKSPACE_DIR"
    echo "      cp -r $BACKUP_DIR/agent $AGENT_DIR"
    echo "      cp $BACKUP_DIR/openclaw.json $MAIN_CONFIG"
    echo ""
fi
echo "💡 Tip: Use --dry-run next time to preview changes before deleting"
echo ""
