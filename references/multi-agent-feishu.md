# Multi-Agent Feishu Configuration Guide

This guide explains how to set up multiple OpenClaw Agents with dedicated Feishu applications.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                   OpenClaw Gateway                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │    Agent 1   │  │    Agent 2   │  │    Agent 3   │      │
│  │   (main)     │  │   (test)     │  │ (customer-   │      │
│  │              │  │              │  │   service)   │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
│         │                 │                 │               │
│         │                 │                 │               │
│         ▼                 ▼                 ▼               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │              Feishu Channel (Multi-Account)         │   │
│  ├─────────────────────────────────────────────────────┤   │
│  │  accounts:                                          │   │
│  │    - default → cli_xxxx_main (Main Bot)     │   │
│  │    - test-agent-feishu-account → cli_test...       │   │
│  │    - customer-service-feishu-account → cli_cs...   │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
└─────────────────────────────────────────────────────────────┘
           │                    │                    │
           ▼                    ▼                    ▼
    ┌────────────┐      ┌────────────┐      ┌────────────┐
    │  Feishu    │      │  Feishu    │      │  Feishu    │
    │   App 1    │      │   App 2    │      │   App 3    │
    │  (Main)    │      │  (Test)    │      │  (CS Bot)  │
    └────────────┘      └────────────┘      └────────────┘
```

## Configuration Structure

### Single Account (Default)
```json
{
  "channels": {
    "feishu": {
      "enabled": true,
      "appId": "cli_xxxxx",
      "appSecret": "secret",
      "connectionMode": "websocket",
      "domain": "feishu",
      "groupPolicy": "open"
    }
  }
}
```

### Multi-Account (Required for Multiple Agents)
```json
{
  "channels": {
    "feishu": {
      "enabled": true,
      "accounts": {
        "default": {
          "appId": "cli_main123",
          "appSecret": "main_secret",
          "connectionMode": "websocket",
          "domain": "feishu",
          "groupPolicy": "open",
          "enabled": true
        },
        "customer-service-feishu-account": {
          "appId": "cli_cs456",
          "appSecret": "cs_secret",
          "connectionMode": "websocket",
          "domain": "feishu",
          "groupPolicy": "open",
          "enabled": true
        },
        "coding-assistant-feishu-account": {
          "appId": "cli_code789",
          "appSecret": "code_secret",
          "connectionMode": "websocket",
          "domain": "feishu",
          "groupPolicy": "open",
          "enabled": true
        }
      }
    }
  }
}
```

## Agent Bindings

Each agent is bound to a specific Feishu account:

```bash
# Main agent uses default account (no explicit binding needed)
# test-agent uses default account
openclaw agents bind --agent test-agent --bind feishu

# customer-service uses dedicated account
openclaw agents bind --agent customer-service --bind feishu:customer-service-feishu-account

# coding-assistant uses another dedicated account
openclaw agents bind --agent coding-assistant --bind feishu:coding-assistant-feishu-account
```

## Setup Workflow

### Step 1: Create Feishu Apps

For each agent, create a separate Feishu enterprise app:

| Agent Role | Feishu App Name | App ID | Purpose |
|------------|-----------------|--------|---------|
| main | Main Assistant | cli_xxxx_main | General purpose |
| customer-service | CS Bot | cli_cs1234567890 | Customer support |
| coding-assistant | Code Helper | cli_code12345678 | Programming help |
| research-helper | Research Bot | cli_research12345 | Information gathering |

### Step 2: Create Agents with Dedicated Feishu Apps

Use the `create-agent-with-feishu.sh` script:

```bash
# Create customer service agent
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_cs1234567890 \
  --feishu-app-secret cs_secret_key_here

# Create coding assistant agent
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/create-agent-with-feishu.sh \
  --role coding-assistant \
  --feishu-app-id cli_code12345678 \
  --feishu-app-secret code_secret_key_here
```

### Step 3: Verify Configuration

```bash
# List all agents
openclaw agents list

# Check bindings
openclaw agents bindings

# List Feishu accounts
openclaw channels list

# Validate specific agent
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-agent.sh --role customer-service
```

### Step 4: Restart Gateway

```bash
openclaw gateway restart
```

### Step 5: Test Each Agent

1. Open WebUI
2. Select the agent from the dropdown
3. Send a message via the corresponding Feishu bot
4. Verify the response comes from the correct agent

## Benefits of Multi-Agent Setup

### Isolation
- **Independent Memory**: Each agent has its own MEMORY.md and conversation history
- **Separate Identity**: Different personalities, names, and behaviors
- **Dedicated Credentials**: API keys and secrets are isolated

### Specialization
- **Role-Specific Training**: Each agent can have different system prompts
- **Custom Workspaces**: Different tools and configurations per agent
- **Targeted Knowledge**: Specialized memory and context per role

### Security
- **Credential Separation**: Compromised bot doesn't affect others
- **Access Control**: Different allowlists per agent
- **Audit Trail**: Clear separation of which agent did what

### Scalability
- **Independent Scaling**: Scale agents based on demand
- **Load Distribution**: Different agents handle different workloads
- **Easy Addition**: Add new agents without disrupting existing ones

## Troubleshooting

### Agent Not Receiving Messages

1. Check binding: `openclaw agents bindings`
2. Verify Feishu account: `openclaw channels list`
3. Check Feishu app is published
4. Verify bot is added to the chat

### Wrong Agent Responding

1. Check routing bindings are correct
2. Verify each agent has unique Feishu account
3. Ensure Feishu apps are using different bot accounts

### Configuration Migration

If you have existing single-account config, the script automatically migrates it:

```bash
# Automatic migration happens when first multi-account agent is created
# Or run manually:
openclaw doctor --fix
```

## Best Practices

1. **Naming Convention**: Use `<agent-role>-feishu-account` for account IDs
2. **Documentation**: Keep a table of agents and their Feishu apps
3. **Backup**: Always backup config before major changes
4. **Testing**: Test each agent independently before production use
5. **Monitoring**: Check logs for each agent separately

## Example Setup Script

For批量 creating multiple agents:

```bash
#!/bin/bash
# setup-multi-agent.sh

AGENTS=(
  "customer-service:cli_cs123:cs_secret"
  "coding-assistant:cli_code456:code_secret"
  "research-helper:cli_res789:res_secret"
)

for agent_config in "${AGENTS[@]}"; do
  IFS=':' read -r role app_id app_secret <<< "$agent_config"
  
  ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/create-agent-with-feishu.sh \
    --role "$role" \
    --feishu-app-id "$app_id" \
    --feishu-app-secret "$app_secret"
done

openclaw gateway restart
```

## Related Files

- `scripts/create-agent-with-feishu.sh` - Main script for multi-account setup
- `scripts/validate-agent.sh` - Validation with account checking
- `references/feishu-setup.md` - Individual Feishu app setup
- `references/config-template.json` - Configuration template
