#!/bin/bash
# batch-create.sh - Create multiple OpenClaw Agents at once
# Usage: ./batch-create.sh --config <config.json> [--dry-run]
# Version: 3.0

set -e

CONFIG_FILE=""
OPENCLAW_DIR="$HOME/.openclaw"
DRY_RUN=false
VERBOSE=false
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

while [[ $# -gt 0 ]]; do
    case $1 in
        --config)
            CONFIG_FILE="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 --config <config.json> [--dry-run]"
            exit 1
            ;;
    esac
done

if [[ -z "$CONFIG_FILE" ]]; then
    echo "❌ Error: --config is required"
    echo "Usage: $0 --config <config.json> [--dry-run]"
    echo ""
    echo "Config format:"
    echo '{'
    echo '  "agents": ['
    echo '    {'
    echo '      "role": "customer-service",'
    echo '      "feishuAppId": "cli_cs123",'
    echo '      "feishuAppSecret": "cs_secret",'
    echo '      "allowAgents": ["main", "manager"]'
    echo '    }'
    echo '  ],'
    echo '  "globalSettings": {'
    echo '    "sessionVisibility": "all",'
    echo '    "apiKey": "sk-shared-key"'
    echo '  }'
    echo '}'
    exit 1
fi

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "❌ Error: Config file not found: $CONFIG_FILE"
    exit 1
fi

echo "╔══════════════════════════════════════════════════════════╗"
echo "║          Batch Create OpenClaw Agents"
if [[ "$DRY_RUN" == "true" ]]; then
    echo "║              (DRY RUN - No changes made)"
fi
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# Parse config and validate
echo "📋 Step 1/3: Parsing configuration..."
python3 << PYTHON_EOF
import json
import sys

config_path = "$CONFIG_FILE"

try:
    with open(config_path, 'r') as f:
        config = json.load(f)
    
    agents = config.get('agents', [])
    if not agents:
        print("❌ Error: No agents defined in config")
        sys.exit(1)
    
    print(f"   ✅ Found {len(agents)} agent(s) to create:")
    print("")
    
    for i, agent in enumerate(agents, 1):
        role = agent.get('role', 'unknown')
        app_id = agent.get('feishuAppId', 'N/A')
        has_secret = bool(agent.get('feishuAppSecret'))
        allow_agents = agent.get('allowAgents', [])
        
        print(f"   {i}. Role: {role}")
        print(f"      Feishu App ID: {app_id}")
        print(f"      App Secret: {'✓ configured' if has_secret else '✗ MISSING'}")
        if allow_agents:
            print(f"      Allow Agents: {', '.join(allow_agents)}")
        print("")
    
    # Validate required fields
    errors = []
    for i, agent in enumerate(agents):
        if not agent.get('role'):
            errors.append(f"Agent {i+1}: missing 'role'")
        if not agent.get('feishuAppId'):
            errors.append(f"Agent {i+1} ({agent.get('role', 'unknown')}): missing 'feishuAppId'")
        if not agent.get('feishuAppSecret'):
            errors.append(f"Agent {i+1} ({agent.get('role', 'unknown')}): missing 'feishuAppSecret'")
    
    if errors:
        print("❌ Validation errors:")
        for error in errors:
            print(f"   - {error}")
        sys.exit(1)
    
    print("✅ Configuration validated successfully")
    
except json.JSONDecodeError as e:
    print(f"❌ Invalid JSON: {e}")
    sys.exit(1)
except Exception as e:
    print(f"❌ Error: {e}")
    sys.exit(1)
PYTHON_EOF

if [[ $? -ne 0 ]]; then
    exit 1
fi

# Dry run - stop here
if [[ "$DRY_RUN" == "true" ]]; then
    echo ""
    echo "ℹ️  DRY RUN complete. No agents were created."
    echo ""
    echo "To proceed with creation, run without --dry-run:"
    echo "   $0 --config $CONFIG_FILE"
    echo ""
    exit 0
fi

# Confirmation
echo ""
read -p "⚠️  Ready to create agents. Continue? (type 'yes' to confirm): " confirm
if [[ "$confirm" != "yes" ]]; then
    echo "❌ Aborted."
    exit 0
fi

# Create agents
echo ""
echo "🚀 Step 2/3: Creating agents..."
echo ""

python3 << PYTHON_EOF
import json
import subprocess
import sys
import os

config_path = "$CONFIG_FILE"
script_dir = "$SCRIPT_DIR"

try:
    with open(config_path, 'r') as f:
        config = json.load(f)
    
    agents = config.get('agents', [])
    global_settings = config.get('globalSettings', {})
    
    session_visibility = global_settings.get('sessionVisibility', 'all')
    api_key = global_settings.get('apiKey', '')
    
    results = []
    
    for i, agent in enumerate(agents, 1):
        role = agent['role']
        app_id = agent['feishuAppId']
        app_secret = agent['feishuAppSecret']
        allow_agents = agent.get('allowAgents', [])
        deny_agents = agent.get('denyAgents', [])
        
        print(f"╔══════════════════════════════════════════════════════════╗")
        print(f"║ Creating Agent {i}/{len(agents)}: {role}")
        print(f"╚══════════════════════════════════════════════════════════╝")
        
        # Build command
        cmd = [
            f"{script_dir}/create-agent-with-feishu.sh",
            "--role", role,
            "--feishu-app-id", app_id,
            "--feishu-app-secret", app_secret
        ]
        
        if api_key:
            cmd.extend(["--api-key", api_key])
        
        if allow_agents:
            cmd.extend(["--allow-agents", ",".join(allow_agents)])
        
        if deny_agents:
            cmd.extend(["--deny-agents", ",".join(deny_agents)])
        
        cmd.extend(["--session-visibility", session_visibility])
        
        print(f"Running: {' '.join(cmd)}")
        print("")
        
        # Run creation script
        try:
            result = subprocess.run(cmd, capture_output=True, text=True)
            if result.returncode == 0:
                print(result.stdout)
                results.append({"role": role, "status": "success"})
                print(f"✅ Agent '{role}' created successfully")
            else:
                print(result.stderr)
                results.append({"role": role, "status": "failed", "error": result.stderr})
                print(f"❌ Agent '{role}' creation failed")
        except Exception as e:
            results.append({"role": role, "status": "failed", "error": str(e)})
            print(f"❌ Agent '{role}' creation failed: {e}")
        
        print("")
    
    # Summary
    print("╔══════════════════════════════════════════════════════════╗")
    print("║              Batch Creation Summary                      ║"
)
    print("╚══════════════════════════════════════════════════════════╝")
    print("")
    
    success_count = sum(1 for r in results if r['status'] == 'success')
    fail_count = len(results) - success_count
    
    print(f"   Total: {len(results)} agents")
    print(f"   ✅ Success: {success_count}")
    print(f"   ❌ Failed: {fail_count}")
    print("")
    
    if fail_count > 0:
        print("Failed agents:")
        for r in results:
            if r['status'] == 'failed':
                print(f"   - {r['role']}: {r.get('error', 'Unknown error')}")
        print("")
    
    # Exit with error if any failed
    if fail_count > 0:
        sys.exit(1)
    
except Exception as e:
    print(f"❌ Batch creation failed: {e}")
    sys.exit(1)
PYTHON_EOF

CREATION_RESULT=$?

# Final steps
echo ""
echo "🔧 Step 3/3: Finalizing..."
echo ""

if [[ $CREATION_RESULT -eq 0 ]]; then
    echo "✅ All agents created successfully!"
    echo ""
    echo "🚀 Next Steps:"
    echo ""
    echo "   1. Restart Gateway:"
    echo "      openclaw gateway restart"
    echo ""
    echo "   2. Verify all agents:"
    echo "      openclaw agents list"
    echo "      openclaw agents bindings"
    echo ""
    echo "   3. Validate each agent:"
    python3 << PYTHON_EOF
import json
with open("$CONFIG_FILE", 'r') as f:
    config = json.load(f)
for agent in config.get('agents', []):
    role = agent.get('role')
    print(f"      {SCRIPT_DIR}/validate-agent.sh --role {role}")
PYTHON_EOF
    echo ""
    echo "   4. Test each Feishu bot by sending a message"
    echo ""
else
    echo "⚠️  Some agents failed to create. Please review errors above."
    echo ""
    echo "💡 Tips:"
    echo "   - Check if Feishu credentials are valid"
    echo "   - Ensure role names are unique"
    echo "   - Run with --dry-run first to preview"
    echo ""
fi

exit $CREATION_RESULT
