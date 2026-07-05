#!/bin/bash
# validate-agent.sh - Validate an OpenClaw Agent installation
# Usage: ./validate-agent.sh --role <rolename>

set +e

ROLE=""
OPENCLAW_DIR="$HOME/.openclaw"
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --role)
            ROLE="$2"
            shift 2
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

if [[ -z "$ROLE" ]]; then
    echo "❌ Error: --role is required"
    echo "Usage: $0 --role <rolename>"
    exit 1
fi

WORKSPACE_DIR="$OPENCLAW_DIR/workspace_${ROLE}"
AGENT_DIR="$OPENCLAW_DIR/agents/${ROLE}"
AGENT_AGENT_DIR="$AGENT_DIR/agent"
MAIN_CONFIG="$OPENCLAW_DIR/openclaw.json"
FEISHU_ACCOUNT_ID="${ROLE}-feishu-account"

echo "╔══════════════════════════════════════════════════════════╗"
echo "║            Validating Agent: $ROLE                      ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

ERRORS=0
WARNINGS=0
CHECKS_PASSED=0

# Helper function
check_pass() {
    echo "  ✅ $1"
    ((CHECKS_PASSED++))
}

check_warn() {
    echo "  ⚠️  $1"
    ((WARNINGS++))
}

check_error() {
    echo "  ❌ $1"
    ((ERRORS++))
}

# Check workspace directory
echo "📁 Checking workspace..."
if [[ -d "$WORKSPACE_DIR" ]]; then
    check_pass "Workspace exists: $WORKSPACE_DIR"
else
    check_error "Workspace missing: $WORKSPACE_DIR"
fi

# Check required workspace files
echo ""
echo "📋 Checking required files..."
REQUIRED_FILES=("AGENTS.md" "SOUL.md" "USER.md" "IDENTITY.md" "TOOLS.md" "HEARTBEAT.md" "MEMORY.md")
for file in "${REQUIRED_FILES[@]}"; do
    if [[ -f "$WORKSPACE_DIR/$file" ]]; then
        check_pass "$file exists"
        
        # Special checks for specific files
        if [[ "$file" == "IDENTITY.md" && "$VERBOSE" == "true" ]]; then
            # Check if variables are expanded (no $ROLE or similar)
            if grep -q '\$ROLE\|\${ROLE}' "$WORKSPACE_DIR/$file" 2>/dev/null; then
                check_warn "$file contains unexpanded variables"
            fi
        fi
        
        if [[ "$file" == "MEMORY.md" && "$VERBOSE" == "true" ]]; then
            # Check if it contains agent-specific info
            if grep -q "$ROLE" "$WORKSPACE_DIR/$file" 2>/dev/null; then
                if $VERBOSE; then check_pass "$file contains agent-specific info"; fi
            else
                check_warn "$file may not contain agent-specific info"
            fi
        fi
    else
        check_error "$file missing"
    fi
done

# Check memory directory
echo ""
echo "📝 Checking memory structure..."
if [[ -d "$WORKSPACE_DIR/memory" ]]; then
    check_pass "Memory directory exists"
    
    # Check for today's memory file
    TODAY=$(date +%Y-%m-%d)
    if [[ -f "$WORKSPACE_DIR/memory/${TODAY}.md" ]]; then
        check_pass "Today's memory file exists (${TODAY}.md)"
    else
        check_warn "Today's memory file missing (${TODAY}.md)"
    fi
else
    check_error "Memory directory missing"
fi

# Check workspace openclaw.json
if [[ -f "$WORKSPACE_DIR/openclaw.json" ]]; then
    check_pass "workspace/openclaw.json exists"
    if python3 -c "import json; json.load(open('$WORKSPACE_DIR/openclaw.json'))" 2>/dev/null; then
        check_pass "workspace/openclaw.json is valid JSON"
    else
        check_error "workspace/openclaw.json is invalid JSON"
    fi
else
    check_error "workspace/openclaw.json missing"
fi

# Check agent runtime directory
echo ""
echo "🔧 Checking agent runtime..."
if [[ -d "$AGENT_DIR" ]]; then
    check_pass "Agent directory exists: $AGENT_DIR"
else
    check_error "Agent directory missing: $AGENT_DIR"
fi

if [[ -d "$AGENT_AGENT_DIR" ]]; then
    check_pass "Agent agent directory exists"
else
    check_error "Agent agent directory missing"
fi

# Check auth-profiles.json
if [[ -f "$AGENT_AGENT_DIR/auth-profiles.json" ]]; then
    check_pass "auth-profiles.json exists"
    if python3 -c "import json; json.load(open('$AGENT_AGENT_DIR/auth-profiles.json'))" 2>/dev/null; then
        check_pass "auth-profiles.json is valid JSON"
        
        # Check if API key is present
        if python3 -c "import json; d=json.load(open('$AGENT_AGENT_DIR/auth-profiles.json')); assert 'profiles' in d" 2>/dev/null; then
            check_pass "auth-profiles.json has profiles"
        else
            check_warn "auth-profiles.json may be missing profiles"
        fi
    else
        check_error "auth-profiles.json is invalid JSON"
    fi
else
    check_error "auth-profiles.json missing"
fi

# Check models.json
if [[ -f "$AGENT_AGENT_DIR/models.json" ]]; then
    check_pass "models.json exists"
    if python3 -c "import json; json.load(open('$AGENT_AGENT_DIR/models.json'))" 2>/dev/null; then
        check_pass "models.json is valid JSON"
    else
        check_error "models.json is invalid JSON"
    fi
else
    check_warn "models.json missing (will use defaults)"
fi

# Check registration in main config
echo ""
echo "📝 Checking main configuration..."
if [[ -f "$MAIN_CONFIG" ]]; then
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
        # Check if using new format (just in workspace, not in list)
        print("no")
except Exception as e:
    print("error")
PYTHON_EOF
)
    if [[ "$AGENT_REGISTERED" == "yes" ]]; then
        check_pass "Agent registered in openclaw.json"
    else
        check_error "Agent NOT registered in openclaw.json"
    fi
else
    check_error "Main config missing: $MAIN_CONFIG"
fi

# Check Feishu binding using OpenClaw CLI
echo ""
echo "📱 Checking channel binding..."
BINDINGS=$(openclaw agents bindings 2>/dev/null | grep -E "^\s*-\s*${ROLE}\s*<-\s*feishu" || true)

if [[ -n "$BINDINGS" ]]; then
    check_pass "Feishu channel bound to agent"
    echo "     Binding: $BINDINGS"
    
    # Check if it's using a dedicated account
    if echo "$BINDINGS" | grep -q "accountId="; then
        ACCOUNT=$(echo "$BINDINGS" | sed 's/.*accountId=//')
        check_pass "Dedicated Feishu account: $ACCOUNT"
        
        # Verify account exists in config
        ACCOUNT_CONFIG=$(python3 << PYTHON_EOF
import json
try:
    with open("$MAIN_CONFIG", 'r') as f:
        config = json.load(f)
    feishu = config.get('channels', {}).get('feishu', {})
    accounts = feishu.get('accounts', {})
    account_id = "$ACCOUNT"
    if account_id in accounts:
        acct = accounts[account_id]
        app_id = acct.get('appId', 'MISSING')
        has_secret = bool(acct.get('appSecret'))
        print(f"configured|{app_id}|{has_secret}")
    else:
        print("not_found")
except Exception as e:
    print(f"error|{e}")
PYTHON_EOF
)
        if [[ "$ACCOUNT_CONFIG" == "not_found" ]]; then
            check_error "Account not found in config"
        elif [[ "$ACCOUNT_CONFIG" == error* ]]; then
            check_warn "Could not verify account config"
        else
            IFS='|' read -r STATUS APP_ID HAS_SECRET <<< "$ACCOUNT_CONFIG"
            echo "     App ID: $APP_ID"
            if [[ "$HAS_SECRET" == "True" ]]; then
                check_pass "App Secret configured"
            else
                check_error "App Secret MISSING"
            fi
        fi
    else
        check_pass "Using default Feishu account"
    fi
else
    # Check if agent is in config but not bound
    AGENT_IN_CONFIG=$(python3 << PYTHON_EOF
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
    if [[ "$AGENT_IN_CONFIG" == "yes" ]]; then
        check_warn "Agent registered but Feishu not bound"
        echo "     Run: openclaw agents bind --agent $ROLE --bind feishu"
    else
        check_warn "Agent not bound to any channel (may be intentional)"
    fi
fi

# Check credentials directory
echo ""
echo "🔐 Checking credentials..."
CREDENTIALS_DIR="$OPENCLAW_DIR/credentials/${ROLE}"
if [[ -d "$CREDENTIALS_DIR" ]]; then
    check_pass "Credentials directory exists"
    if [[ -f "$CREDENTIALS_DIR/allowed-users.json" ]]; then
        check_pass "allowed-users.json exists"
    else
        check_warn "allowed-users.json missing"
    fi
else
    check_warn "Credentials directory missing (may use main credentials)"
fi

# Check permissions
echo ""
echo "🔒 Checking permissions..."
if [[ -f "$AGENT_AGENT_DIR/auth-profiles.json" ]]; then
    PERMS=$(stat -f "%Lp" "$AGENT_AGENT_DIR/auth-profiles.json" 2>/dev/null || stat -c "%a" "$AGENT_AGENT_DIR/auth-profiles.json" 2>/dev/null || echo "unknown")
    if [[ "$PERMS" == "600" || "$PERMS" == "unknown" ]]; then
        check_pass "auth-profiles.json has secure permissions ($PERMS)"
    else
        check_warn "auth-profiles.json permissions should be 600 (currently $PERMS)"
    fi
fi

# Check workspace directory permissions
if [[ -d "$WORKSPACE_DIR" ]]; then
    PERMS=$(stat -f "%Lp" "$WORKSPACE_DIR" 2>/dev/null || stat -c "%a" "$WORKSPACE_DIR" 2>/dev/null || echo "unknown")
    if [[ "$PERMS" == "700" || "$PERMS" == "unknown" ]]; then
        if $VERBOSE; then check_pass "Workspace has secure permissions ($PERMS)"; fi
    else
        check_warn "Workspace permissions should be 700 (currently $PERMS)"
    fi
fi

# Check agent-to-agent configuration
echo ""
echo "🤝 Checking agent-to-agent configuration..."
if [[ -f "$WORKSPACE_DIR/openclaw.json" ]]; then
    A2A_CONFIG=$(python3 << PYTHON_EOF
import json
try:
    with open("$WORKSPACE_DIR/openclaw.json", 'r') as f:
        config = json.load(f)
    tools = config.get('tools', {})
    a2a = tools.get('agentToAgent', {})
    sessions = tools.get('sessions', {})
    
    enabled = a2a.get('enabled', False)
    allow = a2a.get('allow', [])
    deny = a2a.get('deny', [])
    visibility = sessions.get('visibility', 'own')
    
    print(f"enabled:{enabled}")
    print(f"allow:{','.join(allow) if allow else 'none'}")
    print(f"deny:{','.join(deny) if deny else 'none'}")
    print(f"visibility:{visibility}")
except Exception as e:
    print(f"error:{e}")
PYTHON_EOF
)
    if [[ "$A2A_CONFIG" == error* ]]; then
        check_warn "Could not parse agent-to-agent config"
    else
        ENABLED=$(echo "$A2A_CONFIG" | grep "^enabled:" | cut -d: -f2)
        ALLOW=$(echo "$A2A_CONFIG" | grep "^allow:" | cut -d: -f2)
        VISIBILITY=$(echo "$A2A_CONFIG" | grep "^visibility:" | cut -d: -f2)
        
        if [[ "$ENABLED" == "True" ]]; then
            check_pass "Agent-to-agent communication enabled"
            if [[ "$ALLOW" != "none" ]]; then
                check_pass "Allow list configured: $ALLOW"
            else
                check_warn "No explicit allow list (open communication)"
            fi
            check_pass "Session visibility: $VISIBILITY"
        else
            if $VERBOSE; then echo "   ℹ️  Agent-to-agent communication disabled"; fi
        fi
    fi
fi

# Check credentials directory
echo ""
echo "🔐 Checking credentials..."
CREDENTIALS_DIR="$OPENCLAW_DIR/credentials/${ROLE}"
if [[ -d "$CREDENTIALS_DIR" ]]; then
    check_pass "Credentials directory exists"
    if [[ -f "$CREDENTIALS_DIR/allowed-users.json" ]]; then
        check_pass "allowed-users.json exists"
        
        # Check if allowlist is configured
        ALLOWLIST_COUNT=$(python3 << PYTHON_EOF
import json
try:
    with open("$CREDENTIALS_DIR/allowed-users.json", 'r') as f:
        config = json.load(f)
    allow_from = config.get('allowFrom', [])
    print(len(allow_from))
except:
    print("0")
PYTHON_EOF
)
        if [[ "$ALLOWLIST_COUNT" -gt 0 ]]; then
            check_pass "User allowlist configured ($ALLOWLIST_COUNT users)"
        else
            check_warn "User allowlist is empty (open to all users)"
        fi
    else
        check_warn "allowed-users.json missing"
    fi
else
    if $VERBOSE; then check_warn "Credentials directory missing (may use main credentials)"; fi
fi

# Summary
echo ""
echo "═══════════════════════════════════════════════════════════"
echo "📊 Validation Summary"
echo "═══════════════════════════════════════════════════════════"
echo "   Checks Passed: $CHECKS_PASSED"
echo "   Warnings: $WARNINGS"
echo "   Errors: $ERRORS"
echo "═══════════════════════════════════════════════════════════"

if [[ $ERRORS -eq 0 && $WARNINGS -eq 0 ]]; then
    echo ""
    echo "✅ Validation PASSED - Agent is ready!"
    echo ""
    echo "🚀 Next steps:"
    echo "   1. Restart Gateway: openclaw gateway restart"
    echo "   2. Open WebUI and select agent: $ROLE"
    echo "   3. Test by sending a message"
    echo ""
elif [[ $ERRORS -eq 0 ]]; then
    echo ""
    echo "✅ Validation PASSED with $WARNINGS warning(s)"
    echo ""
    echo "⚠️  Warnings should be reviewed but don't block usage."
    echo ""
else
    echo ""
    echo "❌ Validation FAILED with $ERRORS error(s) and $WARNINGS warning(s)"
    echo ""
    echo "🔧 Please fix the errors above before using the agent."
    echo ""
fi
echo "═══════════════════════════════════════════════════════════"

if [[ $ERRORS -gt 0 ]]; then
    exit 1
fi

exit 0
