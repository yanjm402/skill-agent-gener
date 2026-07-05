---
name: agent-gener
version: 3.6.0
released: 2026-07-05
license: MIT
platforms: macOS / Linux / Windows (WSL or Git Bash)
description: Create new OpenClaw Agent instances with independent workspaces, configurations, and dedicated Feishu app bindings. Use when user wants to create a new Agent with a specific role (e.g., customer service bot, coding assistant, research helper) that runs independently from the main Agent with its own Feishu application.
---

# Agent Generator Skill v3.6

**Production-Ready Multi-Agent Architecture + Shared Knowledge Base + Security Hardened**

This skill helps create new OpenClaw Agent instances that are fully independent from the main Agent. Each new Agent has its own workspace, memory, configuration, and can be bound to a dedicated Feishu application for complete isolation.

**v3.6 Note**: Versioned snapshot of v3.5 (no functional changes). v3.5.0 package archives preserved at `~/.openclaw/packages/v3.5.0-archive-20260705/`. Source backup at `~/.openclaw/workspace_dev/agent-gener-v3.5.0-backup-20260705/`.

## 🎯 Design Principles

1. **Independence**: Each agent runs in complete isolation with dedicated resources
2. **Security**: Credentials separated, communication explicitly controlled
3. **Scalability**: Support 2-20+ agents with consistent architecture
4. **Operability**: Comprehensive validation, monitoring, and rollback tools
5. **Collaboration**: Built-in agent-to-agent communication with fine-grained access control
6. **Automation**: Shared knowledge base enables boss-out, auto-pilot task completion

## 🚀 Ultimate Goal

> **Boss gives one clear requirement, the agent team automatically completes the rest.**

After creating agents with this skill, use the **Shared Knowledge Base** setup to enable:
- Task decomposition by Manager
- Parallel collaboration by Specialists
- Information sharing via shared/notes/
- Real-time progress tracking via tasks.md
- Automatic coordination by Manager

## Core Principles

1. **Independence**: New Agents run completely separate from the main Agent
2. **Isolation**: Each Agent has its own workspace, memory files, session history, and Feishu app
3. **Complete Setup**: Creates all necessary configuration files including MEMORY.md and IDENTITY.md
4. **Multi-Agent Support**: Full support for multiple agents with dedicated Feishu applications
5. **WebUI Registration**: New Agents appear in the WebUI agent list for easy switching
6. **Agent Collaboration**: Built-in support for inter-agent communication and coordination

## Key Features

### ✅ Production-Proven (v3.0)
- **Battle-tested architecture**: Based on 5-agent production deployment (main, manager, researcher, editor, coder)
- **MEMORY.md**: Automatically created with agent info and initial content
- **IDENTITY.md**: Variables properly expanded (role name, creation date, Feishu app ID)
- **Multi-Feishu Support**: Each agent can have its own Feishu app with dedicated credentials
- **Agent-to-Agent Communication**: Configurable allow/deny lists for secure collaboration

### 📊 Real-World Architecture Example

```
Production Deployment: 5 Agents with Dedicated Feishu Apps

┌─────────────────────────────────────────────────────────────────┐
│                     OpenClaw Gateway                            │
│  Port: 18789 · Auth: Token · Tailscale: Off                     │
└─────────────────────────────────────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│    main       │   │  researcher   │   │    manager    │
│  (default)    │   │ (research-    │   │ (manager-     │
│  cli_a93f...  │   │  feishu-acct) │   │  feishu-acct) │
│  cli_a959e... │   │  cli_a959e... │   │  cli_a9402... │
└───────────────┘   └───────────────┘   └───────────────┘
        │                     │                     │
        ▼                     ▼                     ▼
┌───────────────┐   ┌───────────────┐
│    coder      │   │    editor     │
│ (coder-       │   │ (editor-      │
│  feishu-acct) │   │  feishu-acct) │
│ cli_a959d...  │   │ cli_a959d...  │
└───────────────┘   └───────────────┘

Agent-to-Agent Communication Matrix:
┌──────────┬──────┬────────────┬─────────┬────────┬────────┐
│  From →  │ main │ researcher │ manager │ coder  │ editor │
│   To ↓   │      │            │         │        │        │
├──────────┼──────┼────────────┼─────────┼────────┼────────┤
│ main     │  -   │     ✓      │    ✓    │   ✓    │   ✓    │
│ researcher│ ✓   │     -      │    ✓    │   ✓    │   ✓    │
│ manager  │ ✓   │     ✓      │    -    │   ✓    │   ✓    │
│ coder    │ ✓   │     ✓      │    ✓    │   -    │   ✓    │
│ editor   │ ✓   │     ✓      │    ✓    │   ✓    │   -    │
└──────────┴──────┴────────────┴─────────┴────────┴────────┘
```

### ✅ Complete File Creation
Every agent gets:
- `AGENTS.md`, `SOUL.md`, `USER.md`, `TOOLS.md`, `HEARTBEAT.md` (copied from main)
- `MEMORY.md` (new - with agent-specific info)
- `IDENTITY.md` (new - with proper variable expansion)
- `memory/YYYY-MM-DD.md` (daily memory file)
- `openclaw.json` (workspace config with agentToAgent settings)
- `agent/auth-profiles.json` (API credentials)
- `agent/models.json` (model configuration)
- `credentials/<agent>/allowed-users.json` (user allowlist)

### 📁 Standard Directory Structure

```
~/.openclaw/
├── openclaw.json              # Global config (multi-account Feishu, bindings)
├── agents/
│   ├── main/agent/            # Main agent runtime
│   ├── manager/agent/         # Manager agent runtime
│   ├── researcher/agent/      # Researcher agent runtime
│   ├── editor/agent/          # Editor agent runtime
│   └── coder/agent/           # Coder agent runtime
├── workspace/                 # Main agent workspace
├── workspace_manager/         # Manager workspace
├── workspace_researcher/      # Researcher workspace
├── workspace_editor/          # Editor workspace
├── workspace_coder/           # Coder workspace
└── credentials/
│   ├── main/                  # Main agent credentials
│   ├── manager/               # Manager credentials
│   └── ...                    # Per-agent credentials
```

### ✅ Multi-Agent + Multi-Feishu Architecture

**Production Configuration** (from actual 5-agent deployment):

```json
{
  "channels": {
    "feishu": {
      "accounts": {
        "default": {
          "appId": "cli_xxxx_main",
          "appSecret": "<your-app-secret>",
          "enabled": true
        },
        "researcher-feishu-account": {
          "appId": "cli_xxxx_researcher",
          "appSecret": "<your-app-secret>",
          "enabled": true
        },
        "manager-feishu-account": {
          "appId": "cli_xxxx_manager",
          "appSecret": "<your-app-secret>",
          "enabled": true
        },
        "coder-feishu-account": {
          "appId": "cli_xxxx_coder",
          "appSecret": "<your-app-secret>",
          "enabled": true
        },
        "editor-feishu-account": {
          "appId": "cli_xxxx_editor",
          "appSecret": "<your-app-secret>",
          "enabled": true
        }
      }
    }
  },
  "bindings": [
    {"type": "route", "agentId": "researcher", "match": {"channel": "feishu", "accountId": "researcher-feishu-account"}},
    {"type": "route", "agentId": "manager", "match": {"channel": "feishu", "accountId": "manager-feishu-account"}},
    {"type": "route", "agentId": "coder", "match": {"channel": "feishu", "accountId": "coder-feishu-account"}},
    {"type": "route", "agentId": "editor", "match": {"channel": "feishu", "accountId": "editor-feishu-account"}}
  ],
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "researcher", "manager", "editor", "coder"]
    },
    "sessions": {"visibility": "all"}
  }
}
```

### ✅ Agent-to-Agent Communication

**v3.0**: Production-proven agent collaboration with configurable permissions:

| Setting | Values | Default | Description |
|---------|--------|---------|-------------|
| `agentToAgent.enabled` | `true`/`false` | `true` | Enable/disable cross-agent communication |
| `agentToAgent.allow` | `[]` | All agents | Whitelist: agents permitted to communicate |
| `agentToAgent.deny` | `[]` | Empty | Blacklist: agents blocked (takes precedence) |
| `sessions.visibility` | `all`/`own`/`none` | `all` | Session visibility across agents |

**Use Cases**:
- **Task delegation**: customer-service → research-helper → coding-assistant
- **Information sharing**: Share context across specialized agents
- **Security isolation**: Deny sensitive agents from external communication
- **Privacy control**: Limit session visibility to owning agent only

### 🆕 Production-Tested Collaboration Patterns (v3.3)

Based on real-world 5-agent deployment (manager + researcher + editor + coder):

#### Pattern 1: Group Routing + Mention Gating ⭐⭐⭐⭐⭐

**Best for**: Feishu production deployments

**Configuration**:
- 2 Feishu groups: Main Working Group + Collaboration Group
- Precise group routing bindings
- Mention gating to prevent multiple agents responding

**See**: `references/multi-agent-collaboration-best-practices.md#方案 a 群组路由--提及门控`

#### Pattern 2: Hybrid Mode (Group Routing + Agent Communication) ⭐⭐⭐⭐⭐

**Best for**: Flexible production environments

**Configuration**:
- Main group: Only manager (task entry point)
- Collaboration group: All agents with mention gating
- Manager auto-dispatches tasks via `sessions_send`

**Workflow**:
```
Boss → @manager task
     → manager identifies task type (keywords)
     → sessions_send to researcher/editor/coder
     → agent executes and replies
     → manager summarizes → Boss
```

**See**: `references/multi-agent-collaboration-best-practices.md#agent-间任务派发机制`

#### Pattern 3: Task Board Integration

**Features**:
- Shared `tasks.md` kanban board
- Auto-update on task dispatch/completion
- Status tracking: Todo → In Progress → Done

**Location**: `~/.openclaw/shared/tasks.md`

**See**: `references/multi-agent-collaboration-best-practices.md#任务看板示例`

## Workflow

### Step 1: Gather Required Information

Ask the user for:

1. **Agent Role Name** (required)
   - Used for workspace naming: `workspace_<rolename>`
   - Examples: `customer-service`, `coding-assistant`, `research-helper`
   - Format: lowercase, hyphens only, 3-30 characters
   - **Validation**: Must be unique (check existing agents first)

2. **Feishu App Credentials** (required for dedicated Feishu app)
   - App ID (e.g., `cli_xxxx_main`)
   - App Secret (e.g., `<your-app-secret>`)
   - These come from a separate Feishu app created for this Agent
   - See `references/feishu-setup.md` for Feishu app creation guide
   - **Tip**: Create Feishu app BEFORE running the creation script

3. **Agent Identity** (optional)
   - Name, persona, tone preferences
   - If not provided, uses sensible defaults based on role

4. **AI Model Selection** ⭐ **NEW in v3.2** (optional but recommended)
   - Ask: "Do you want to configure a custom AI model for this agent?"
   - If yes, show model selection guide: `references/model-selection-guide.md`
   - Provide role-based recommendations:
     - **manager**: `qwen3.5-plus` (balanced)
     - **researcher**: `qwen3-max` (analysis)
     - **editor**: `qwen3-max` (writing)
     - **coder**: `qwen3-coder-next` (coding specialist)
     - **designer**: `qwen3.5-plus` (multimodal)
   - Use `--model` parameter to specify
   - Example: `--model "modelstudio/qwen3-coder-next"`

5. **Agent Communication Settings** (optional, for collaboration)
   - `--allow-agents`: Comma-separated list of agents allowed to communicate
   - `--deny-agents`: Comma-separated list of agents to block
   - `--session-visibility`: Session visibility level (`all`/`own`/`none`, default: `all`)
   - Example: `--allow-agents "main,coding-assistant,research-helper" --session-visibility "all"`

6. **API Key** (optional)
   - If not provided, copies from main agent
   - Use custom key for complete isolation

### Step 1.5: Pre-Creation Checklist

Before creating a new agent, verify:

- [ ] Role name is unique (not in `openclaw agents list`)
- [ ] Feishu app is created and published
- [ ] Feishu app credentials are valid
- [ ] Workspace directory doesn't already exist
- [ ] User understands the agent's purpose and responsibilities

### Step 2: Choose Creation Mode

**Mode A: Dedicated Feishu App (Production) ⭐ Recommended**
- Each agent gets its own Feishu application
- Complete isolation of credentials and conversations
- Use `scripts/create-agent-with-feishu.sh`
- **Best for**: Production deployments, multi-user environments

**Mode B: Shared Feishu App (Testing)**
- Multiple agents share the default Feishu app
- Good for testing and development
- Use `scripts/create-agent.sh` + manual binding
- **Best for**: Development, single-user testing

**Mode C: Batch Creation (Multiple Agents)**
- Create multiple agents at once
- Use `scripts/batch-create.sh`
- **Best for**: Setting up agent teams

### Step 3: Validate Input

- Check role name format (lowercase, hyphens, 3-30 chars)
- Validate Feishu credentials format (App ID starts with `cli_`)
- Ensure workspace doesn't already exist
- Check agent is not already registered
- Check Feishu app is published (if provided)
- Validate agent-to-agent settings (if provided)

### Step 4: Create Agent Structure

Execute the creation script which:

1. Creates workspace directory: `~/.openclaw/workspace_<rolename>/`
2. Creates agent runtime directory: `~/.openclaw/agents/<rolename>/`
3. Copies base workspace files from main agent
4. Creates all required files:
   - `MEMORY.md` with agent-specific info
   - `IDENTITY.md` with proper variable expansion
   - `openclaw.json` (workspace config) - **includes agentToAgent settings if provided**
   - `agent/auth-profiles.json` (API credentials)
   - `agent/models.json` (model configuration) - ⭐ **Updated with custom model if specified**
   - `memory/YYYY-MM-DD.md` (initial daily memory)
   - `credentials/<agent>/allowed-users.json` (user allowlist)
5. Registers agent using `openclaw agents add`
6. For dedicated Feishu mode:
   - Migrates config to multi-account format if needed
   - Adds new Feishu account with credentials
   - Binds agent to its dedicated account
7. **If agent-to-agent communication is configured**:
   - Writes `tools.agentToAgent` section to workspace `openclaw.json`
   - Configures `tools.sessions.visibility` for cross-agent session access
   - Sets up allow/deny lists for secure communication
8. **If custom model is specified** ⭐:
   - Updates `agent/models.json` with the selected model
   - Sets `model.primary` in workspace `openclaw.json`
   - Validates model availability
9. **Post-creation**:
   - Sets proper file permissions (600 for secrets, 700 for directories)
   - Creates user notification file
   - Generates validation report

### Step 5: Verify and Test

1. Run validation: `scripts/validate-agent.sh --role <rolename>`
2. Check Feishu accounts: `openclaw channels list`
3. Verify bindings: `openclaw agents bindings`
4. Restart Gateway: `openclaw gateway restart`
5. Verify in WebUI: Agent appears in dropdown
6. Test Feishu bot: Send message to corresponding bot
7. Test agent-to-agent (if configured): Send message from another agent

### Step 6: Post-Creation Tasks

- [ ] Update `USER.md` with agent-specific knowledge
- [ ] Customize `IDENTITY.md` if default persona needs adjustment
- [ ] Configure agent-specific tools in `TOOLS.md`
- [ ] Set up heartbeat tasks in `HEARTBEAT.md`
- [ ] Document agent responsibilities in team documentation
- [ ] **For team deployments**: Proceed to Step 8 (Group Routing & Task Dispatch)

### Step 7: Generate Shared Knowledge Base (Recommended)

**Purpose**: Enable automated multi-agent collaboration with team-specific configuration

**Option A: Intelligent Generation (Recommended)**

Generate customized shared knowledge base based on team type, size, and work mechanism:

```bash
# Create team configuration
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/references/team-config-example.json

# Generate customized shared knowledge base
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/generate-shared-knowledge-base.sh \
  --team-config team-config.json
```

**What it does**:
- Analyzes team type (content, development, research, etc.)
- Adapts directory structure to team needs
- Generates team-specific templates
- Configures workflows based on work mechanism
- Updates all agent configurations

**Option B: Standard Setup**

For simple teams or testing:

```bash
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/setup-shared-knowledge-base.sh
```

**What it creates**:
- `~/.openclaw/shared/` directory structure
- `board.md` (team bulletin)
- `tasks.md` (task kanban)
- `notes/` (research, drafts, code)
- Helper scripts (assign-task.sh, update-task.sh, etc.)

**Configuration**:
1. Update global `openclaw.json` with memorySearch extraPaths
2. Update each agent's workspace config with shared directory access
3. Test with demo workflow

**See**: 
- `references/shared-knowledge-base-generator.md` - Intelligent generation guide
- `references/shared-knowledge-base-setup.md` - Standard setup guide

### Step 8: Configure Group Routing & Task Dispatch (Production) ⭐

**Purpose**: Enable seamless multi-agent collaboration with proper message routing and automatic task dispatch.

**When to use**: After creating 2+ agents for a team (e.g., manager + specialists).

**Configuration Steps**:

1. **Create Feishu Groups**:
   - Main Working Group (主工作群): Only manager + boss
   - Collaboration Group (协作群): All agents + boss (observer)

2. **Update Global `openclaw.json`**:
   ```json
   {
     "bindings": [
       {
         "agentId": "manager",
         "match": {
           "channel": "feishu",
           "accountId": "manager-feishu-account",
           "peer": { "kind": "group", "id": "oc_MAIN_GROUP_ID" }
         }
       },
       {
         "agentId": "manager",
         "match": {
           "channel": "feishu",
           "accountId": "manager-feishu-account",
           "peer": { "kind": "group", "id": "oc_COLLAB_GROUP_ID" }
         }
       },
       {
         "agentId": "researcher",
         "match": {
           "channel": "feishu",
           "accountId": "researcher-feishu-account",
           "peer": { "kind": "group", "id": "oc_COLLAB_GROUP_ID" }
         }
       }
       // ... repeat for editor, coder
     ],
     "channels": {
       "feishu": {
         "groups": {
           "oc_COLLAB_GROUP_ID": {
             "requireMention": true
           }
         }
       }
     }
   }
   ```

3. **Configure AI Models** ⭐ (Optional but Recommended):
   - See `references/model-selection-guide.md` for recommendations
   - Configure different models based on agent roles:
     - manager: `qwen3.5-plus` (balanced)
     - researcher: `qwen3-max` (analysis)
     - editor: `qwen3-max` (writing)
     - coder: `qwen3-coder-next` (coding specialist)
   - Use `--model` parameter during creation or edit `openclaw.json`

4. **Configure Agent HEARTBEAT.md**:
   - Copy templates from `references/multi-agent-collaboration-best-practices.md`
   - manager: Task dispatch logic + keyword recognition
   - researcher/editor/coder: Task reception + output norms

5. **Configure manager TOOLS.md**:
   - Add `sessions_send` examples
   - Define task dispatch templates
   - List keyword recognition rules

6. **Restart Gateway**:
   ```bash
   openclaw gateway restart
   ```

7. **Test**:
   - Main group: Only manager responds ✅
   - Collaboration group: Mention gating works ✅
   - Task dispatch: manager → sessions_send → agent ✅
   - Model configuration: Check with `openclaw agents list` ✅

**Complete Guide**: See `references/multi-agent-collaboration-best-practices.md`

**Model Selection Guide**: See `references/model-selection-guide.md`

## Scripts

### create-agent-with-feishu.sh ⭐ (Recommended)

Creates agent with dedicated Feishu app:

```bash
scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_cs1234567890 \
  --feishu-app-secret cs_secret_here
```

**With Agent-to-Agent Communication**:

```bash
scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_cs1234567890 \
  --feishu-app-secret cs_secret_here \
  --allow-agents "main,coding-assistant,research-helper" \
  --deny-agents "test-agent" \
  --session-visibility "all"
```

**Features**:
- ✅ Creates complete workspace structure
- ✅ Generates MEMORY.md with agent info
- ✅ Generates IDENTITY.md with proper variables
- ✅ Adds Feishu account to multi-account config
- ✅ Automatically migrates single-account config if needed
- ✅ Binds agent to dedicated Feishu account
- ✅ Creates credentials directory
- ✅ Configures agent-to-agent communication (if flags provided)
- ✅ Sets up allow/deny lists for secure collaboration
- ✅ Configures session visibility across agents
- ✅ Sets proper file permissions
- ✅ Creates user notification file

### create-agent.sh

Creates agent without Feishu binding (for testing):

```bash
scripts/create-agent.sh --role test-agent
openclaw agents bind --agent test-agent --bind feishu
```

Use when:
- Testing agent creation
- Will configure Feishu later
- Using shared Feishu app

### validate-agent.sh

Validates agent configuration:

```bash
scripts/validate-agent.sh --role customer-service
```

Checks:
- ✅ Workspace exists with all required files
- ✅ MEMORY.md and IDENTITY.md present
- ✅ Agent registered in OpenClaw config
- ✅ Auth profiles configured correctly
- ✅ Feishu binding (if applicable)
- ✅ Dedicated Feishu account (if applicable)
- ✅ Credentials directory exists
- ✅ File permissions are secure
- ✅ agentToAgent config (if applicable)

### batch-create.sh

Create multiple agents at once:

```bash
scripts/batch-create.sh --config agents-config.json
```

Config format:
```json
{
  "agents": [
    {
      "role": "customer-service",
      "feishuAppId": "cli_cs123",
      "feishuAppSecret": "cs_secret",
      "allowAgents": ["main", "manager"]
    },
    {
      "role": "research-helper",
      "feishuAppId": "cli_res456",
      "feishuAppSecret": "res_secret",
      "allowAgents": ["main", "customer-service", "coder"]
    }
  ],
  "globalSettings": {
    "sessionVisibility": "all",
    "apiKey": "sk-shared-key"
  }
}
```

### delete-agent.sh ⭐ (New in v3.0)

Safely remove an agent and clean up configurations:

```bash
scripts/delete-agent.sh --role test-agent [--dry-run]
```

Features:
- ✅ Removes workspace directory
- ✅ Removes agent runtime directory
- ✅ Removes Feishu account from config
- ✅ Removes bindings from config
- ✅ Removes credentials directory
- ✅ Dry-run mode to preview changes
- ✅ Backup before deletion

### interactive-create.sh

Interactive wizard for agent creation:

```bash
scripts/interactive-create.sh
```

Guides user through:
- Role name selection
- Feishu app configuration
- Optional settings
- Confirmation and creation

### create-agent.sh

Creates agent without Feishu binding (for testing):

```bash
scripts/create-agent.sh --role test-agent
openclaw agents bind --agent test-agent --bind feishu
```

Use when:
- Testing agent creation
- Will configure Feishu later
- Using shared Feishu app

### validate-agent.sh

Validates agent configuration:

```bash
scripts/validate-agent.sh --role customer-service
```

Checks:
- ✅ Workspace exists with all required files
- ✅ MEMORY.md and IDENTITY.md present
- ✅ Agent registered in OpenClaw config
- ✅ Auth profiles configured correctly
- ✅ Feishu binding (if applicable)
- ✅ Dedicated Feishu account (if applicable)
- ✅ Credentials directory exists

### interactive-create.sh

Interactive wizard for agent creation:

```bash
scripts/interactive-create.sh
```

Guides user through:
- Role name selection
- Feishu app configuration
- Optional settings
- Confirmation and creation

## Configuration Details

### Workspace Structure

```
~/.openclaw/workspace_<rolename>/
├── AGENTS.md              (copied from main)
├── SOUL.md                (copied from main)
├── USER.md                (copied from main)
├── IDENTITY.md            (generated with agent info)
├── TOOLS.md               (copied from main)
├── MEMORY.md              (generated with agent info) ⭐
├── HEARTBEAT.md           (copied from main)
├── openclaw.json          (workspace config)
└── memory/
    └── YYYY-MM-DD.md      (daily memory file) ⭐
```

### Agent Runtime Structure

```
~/.openclaw/agents/<rolename>/
├── agent/
│   ├── auth-profiles.json (API credentials)
│   └── models.json        (model configuration)
└── sessions/
    └── <session-id>.jsonl (conversation history)
```

### Multi-Account Feishu Configuration

```json
{
  "channels": {
    "feishu": {
      "enabled": true,
      "accounts": {
        "default": {
          "appId": "cli_xxxx_main",
          "appSecret": "<your-app-secret>",
          "connectionMode": "websocket",
          "domain": "feishu",
          "groupPolicy": "open",
          "enabled": true
        },
        "customer-service-feishu-account": {
          "appId": "cli_cs1234567890",
          "appSecret": "cs_secret_key",
          "connectionMode": "websocket",
          "domain": "feishu",
          "groupPolicy": "open",
          "enabled": true
        },
        "coding-assistant-feishu-account": {
          "appId": "cli_code12345678",
          "appSecret": "code_secret_key",
          "connectionMode": "websocket",
          "domain": "feishu",
          "groupPolicy": "open",
          "enabled": true
        }
      }
    }
  },
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "customer-service", "coding-assistant", "research-helper"],
      "deny": ["test-agent"]
    },
    "sessions": {
      "visibility": "all"
    }
  }
}
```

### Agent-to-Agent Communication Configuration

**Workspace openclaw.json** (per-agent configuration):

```json
{
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "coding-assistant", "research-helper"],
      "deny": ["test-agent", "deprecated-bot"]
    },
    "sessions": {
      "visibility": "all"
    }
  }
}
```

**Configuration Options**:

| Field | Values | Description |
|-------|--------|-------------|
| `agentToAgent.enabled` | `true`/`false` | Enable/disable cross-agent communication |
| `agentToAgent.allow` | `[]` | Whitelist: agents permitted to send messages to this agent |
| `agentToAgent.deny` | `[]` | Blacklist: agents blocked from communication (takes precedence) |
| `sessions.visibility` | `all`/`own`/`none` | Session visibility: `all`=all agents, `own`=only this agent, `none`=hidden |

### Agent Bindings

```bash
# Main agent - uses default account (no explicit binding)
# test-agent - uses default account
openclaw agents bind --agent test-agent --bind feishu

# customer-service - uses dedicated account
openclaw agents bind --agent customer-service \
  --bind feishu:customer-service-feishu-account

# coding-assistant - uses dedicated account
openclaw agents bind --agent coding-assistant \
  --bind feishu:coding-assistant-feishu-account
```

## Examples

### Example 1: Customer Service Bot (Production)

```bash
# Create with dedicated Feishu app
scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_cs1234567890 \
  --feishu-app-secret cs_secret_here

# Validate
scripts/validate-agent.sh --role customer-service

# Restart gateway
openclaw gateway restart
```

Creates:
- Workspace: `~/.openclaw/workspace_customer-service`
- Feishu Account: `customer-service-feishu-account`
- Binding: `customer-service <- feishu:customer-service-feishu-account`

### Example 2: Coding Assistant (Production)

```bash
scripts/create-agent-with-feishu.sh \
  --role coding-assistant \
  --feishu-app-id cli_code12345678 \
  --feishu-app-secret code_secret_here
```

### Example 3: Test Agent (Development)

```bash
# Create without Feishu
scripts/create-agent.sh --role test-agent

# Bind to default Feishu
openclaw agents bind --agent test-agent --bind feishu

# Validate
scripts/validate-agent.sh --role test-agent
```

### Example 4: Batch Setup

```bash
#!/bin/bash
# setup-all-agents.sh

AGENTS=(
  "customer-service:cli_cs123:cs_secret"
  "coding-assistant:cli_code456:code_secret"
  "research-helper:cli_res789:res_secret"
)

for agent_config in "${AGENTS[@]}"; do
  IFS=':' read -r role app_id app_secret <<< "$agent_config"
  
  scripts/create-agent-with-feishu.sh \
    --role "$role" \
    --feishu-app-id "$app_id" \
    --feishu-app-secret "$app_secret"
done

openclaw gateway restart
```

### Example 5: Multi-Agent Collaboration Setup

```bash
#!/bin/bash
# setup-collaborative-agents.sh

# Create a team of collaborating agents

# 1. Customer Service Bot - can talk to main and research-helper
scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_cs1234567890 \
  --feishu-app-secret cs_secret \
  --allow-agents "main,research-helper,coding-assistant" \
  --session-visibility "all"

# 2. Research Helper - can talk to all agents
scripts/create-agent-with-feishu.sh \
  --role research-helper \
  --feishu-app-id cli_res1234567890 \
  --feishu-app-secret res_secret \
  --allow-agents "main,customer-service,coding-assistant" \
  --session-visibility "all"

# 3. Coding Assistant - restricted communication
scripts/create-agent-with-feishu.sh \
  --role coding-assistant \
  --feishu-app-id cli_code1234567890 \
  --feishu-app-secret code_secret \
  --allow-agents "main,research-helper" \
  --deny-agents "customer-service" \
  --session-visibility "own"

openclaw gateway restart
```

This creates a collaboration network:
- `customer-service` ↔ `research-helper` ↔ `coding-assistant` (via research-helper)
- `customer-service` cannot directly contact `coding-assistant` (explicitly denied)
- Session visibility configured per agent based on privacy needs

## Common Issues

### MEMORY.md Missing

**Fixed in v2.0+**: Now automatically created with:
- Agent role name
- Creation date
- Feishu app ID
- Initial notes

### IDENTITY.md Variables Not Expanded

**Fixed in v2.0+**: Variables now properly expanded in script:
```bash
ROLE_DISPLAY="${ROLE//-/ }"  # Converts "customer-service" to "customer service"
```

### Feishu Config Not Multi-Account

**Fixed in v2.0+**: Script automatically migrates single-account config to multi-account format.

### Agent Not in WebUI

**Solution**:
1. Check registration: `openclaw agents list`
2. Restart Gateway: `openclaw gateway restart`
3. Clear browser cache
4. Verify agent directory permissions

### Wrong Agent Responding

**Solution**:
1. Verify bindings: `openclaw agents bindings`
2. Ensure each agent has unique Feishu account
3. Check Feishu apps use different bot accounts
4. Verify `bindings` array in `openclaw.json`

### Agent-to-Agent Communication Not Working

**Solution**:
1. Check `tools.agentToAgent.enabled` is `true` in both agents
2. Verify source agent is in target agent's `allow` list
3. Check `sessions.visibility` is set to `all` or appropriate level
4. Restart gateway after config changes
5. Test with simple message first

### Feishu Bot Not Responding

**Solution**:
1. Check Feishu app is published
2. Verify App ID and Secret are correct
3. Check gateway logs: `openclaw logs --follow`
4. Verify bot is added to the chat/group
5. Check `allowed-users.json` includes your user ID

### Configuration Overwrite on Update

**Prevention**:
1. Backup `openclaw.json` before updates
2. Use version control for workspace configs
3. Document custom configurations

## 🔧 Lessons Learned (Production Experience)

### What Worked Well ✅

1. **Dedicated Feishu Apps**: Complete isolation prevents cross-talk and credential leakage
2. **Consistent Naming**: `<role>-feishu-account` pattern is clear and scalable
3. **Multi-Account Config**: Centralized Feishu config simplifies management
4. **Agent-to-Agent**: Enables powerful collaboration patterns
5. **Validation Script**: Catches issues before they become problems

### What We'd Do Differently 💡

1. **Create delete-agent.sh earlier**: Cleanup was manual and error-prone
2. **Add dry-run mode**: Preview changes before committing
3. **Better batch operations**: Managing 5+ agents individually is tedious
4. **Automated testing**: Add integration tests for agent creation
5. **Config templates**: Provide ready-to-use templates for common scenarios

### Security Hardening 🔒

1. **Credential Permissions**: Always use 600 for secrets, 700 for directories
2. **Allowlists**: Use `allowed-users.json` to restrict access
3. **Agent Communication**: Default to explicit allow lists, not open communication
4. **Audit Logs**: Monitor agent actions separately
5. **Secret Rotation**: Plan for periodic credential rotation

## Security Considerations

### Credential Storage 🔐
- Feishu secrets stored with restricted permissions (600)
- API keys in agent-specific auth-profiles.json
- Credentials directory per-agent with allowlists

### Isolation 🛡️
- Each agent runs in separate process context
- Separate workspaces prevent data leakage
- Dedicated Feishu apps prevent cross-talk
- Session history isolated per agent

### Access Control 🔑
- Use `allowFrom` in credentials to restrict users
- Each agent can have different allowlists
- Use `agentToAgent.allow/deny` for inter-agent communication control
- Default deny policy for new agents

### Agent-to-Agent Security 🤝
- **Always configure explicit allow lists** - don't rely on open communication
- **Use deny lists for known-bad agents** - defense in depth
- **Limit session visibility** - use `own` unless `all` is required
- **Audit communication paths** - document which agents can talk to which

### Best Practices ✅
- Never share App Secrets between agents
- Use separate Feishu apps for production
- Regularly rotate credentials (quarterly recommended)
- Monitor agent logs separately
- Review agentToAgent configs periodically
- Remove unused agents from allow lists
- Use `--dry-run` before destructive operations

## Testing Checklist

### Post-Creation Verification

- [ ] Workspace directory exists
- [ ] All required files present (AGENTS.md, SOUL.md, etc.)
- [ ] MEMORY.md contains agent info
- [ ] IDENTITY.md has correct name and role
- [ ] Agent registered: `openclaw agents list`
- [ ] Feishu bound: `openclaw agents bindings`
- [ ] Validation passes: `scripts/validate-agent.sh`
- [ ] Gateway restarted
- [ ] Agent visible in WebUI
- [ ] Feishu bot responds to messages

### Agent-to-Agent Testing (if enabled)

- [ ] Verify `openclaw.json` has `tools.agentToAgent` section
- [ ] Test communication from allowed agents
- [ ] Verify denied agents cannot communicate
- [ ] Confirm session access matches configuration

### Group Routing & Task Dispatch Testing (v3.3+)

- [ ] **Main Working Group**: Send message → Only manager responds ✅
- [ ] **Collaboration Group**: No mention → No response ✅
- [ ] **Collaboration Group**: @researcher → Only researcher responds ✅
- [ ] **Task Dispatch**: @manager "调研 XXX" → manager uses sessions_send ✅
- [ ] **Task Reception**: researcher receives task and confirms ✅
- [ ] **Task Completion**: agent replies + updates tasks.md ✅
- [ ] **Mention Gating**: requireMention enabled in config ✅

### Production Readiness

- [ ] Credentials have proper permissions (600/700)
- [ ] `allowed-users.json` configured
- [ ] Feishu app is published (not draft)
- [ ] Bot added to target chats/groups
- [ ] Monitoring/logging configured
- [ ] Backup strategy in place

### Multi-Agent Team Readiness (v3.3+)

- [ ] Group routing bindings configured in global `openclaw.json`
- [ ] Mention gating enabled for collaboration group
- [ ] manager HEARTBEAT.md has task dispatch logic
- [ ] Specialist HEARTBEAT.md has task reception logic
- [ ] manager TOOLS.md has sessions_send examples
- [ ] Shared tasks.md kanban board created
- [ ] All agents can access `~/.openclaw/shared/`
- [ ] **Model Configuration** ⭐:
  - [ ] Models selected based on agent roles
  - [ ] `agent/models.json` configured correctly
  - [ ] `model.primary` set in workspace `openclaw.json`
  - [ ] Model availability validated
  - [ ] Gateway restarted after model changes

## Related Files

- `scripts/create-agent-with-feishu.sh` - Main creation script (dedicated Feishu)
- `scripts/create-agent.sh` - Basic creation script
- `scripts/validate-agent.sh` - Validation script
- `scripts/interactive-create.sh` - Interactive wizard
- `references/feishu-setup.md` - Feishu app setup guide
- `references/multi-agent-feishu.md` - Multi-agent architecture guide
- `references/config-template.json` - Configuration template

## Version History

### v3.4 (Current) - Enhanced UX + Validation Tools
- ✅ **New**: QUICKSTART.md - 5-minute quick start guide
- ✅ **New**: TROUBLESHOOTING.md - Comprehensive troubleshooting guide
- ✅ **New**: validate-config.sh - Configuration validation script
- ✅ **New**: IMPROVEMENT-ANALYSIS-v4.md - Roadmap to v4.0
- ✅ **Enhanced**: User experience improvements
- ✅ **Enhanced**: Error handling and debugging tools
- ✅ **Enhanced**: Documentation accessibility

### v3.3 - Multi-Agent Collaboration + Differential Model Configuration
- ✅ **New**: Complete multi-agent collaboration guide based on production experience
- ✅ **New**: `references/multi-agent-collaboration-best-practices.md` with 4 routing options comparison
- ✅ **New**: `references/model-selection-guide.md` - AI model selection guide for different agent roles
- ✅ **New**: Differential model configuration for specialized agents (coder/researcher/editor/etc.)
- ✅ **New**: Role-based model recommendations (manager/researcher/editor/coder/designer/video-editor/analyst/operator)
- ✅ **New**: `scripts/configure-agent-models.sh` - Batch model configuration script
- ✅ **New**: Group routing + mention gating configuration (recommended for Feishu)
- ✅ **New**: Agent-to-agent task dispatch mechanism using `sessions_send`
- ✅ **New**: HEARTBEAT.md templates for manager/researcher/editor/coder roles
- ✅ **New**: TOOLS.md templates with task dispatch examples
- ✅ **New**: Task board (tasks.md) workflow integration
- ✅ **New**: Keyword-based task recognition patterns
- ✅ **Enhanced**: Real-world architecture from 5-agent production deployment
- ✅ **Enhanced**: Hybrid mode (Group Routing + Agent Communication) as recommended pattern
- ✅ **Enhanced**: Step 1-4 updated with model selection flow
- ✅ **Enhanced**: Step 4 includes custom model configuration
- ✅ **Enhanced**: Step 8 includes model configuration for teams
- ✅ **Enhanced**: Testing checklist expanded to 19 items

### v3.1 (Current) - Shared Knowledge Base Edition
- ✅ **New**: Shared knowledge base setup for automated collaboration
- ✅ **New**: `setup-shared-knowledge-base.sh` script
- ✅ **New**: Task management scripts (assign-task.sh, update-task.sh, notify-board.sh)
- ✅ **New**: references/shared-knowledge-base-setup.md complete guide
- ✅ **Enhanced**: Step 7 added for shared knowledge base setup
- ✅ **Enhanced**: Ultimate goal documented - "Boss gives one requirement, team auto-completes"
- ✅ **Enhanced**: Five core mechanisms (task decomposition, parallel collaboration, information sharing, progress tracking, automatic coordination)

### v3.0 (Current) - Production Hardened
- ✅ **Battle-tested architecture**: Based on 5-agent production deployment
- ✅ **New script**: `delete-agent.sh` for safe agent removal with dry-run
- ✅ **New script**: `batch-create.sh` for creating multiple agents at once
- ✅ **Enhanced validation**: Added agentToAgent config checks
- ✅ **Improved documentation**: Real-world examples from production
- ✅ **Security hardening**: Default deny policy, explicit allowlists
- ✅ **Better error handling**: Clear error messages and recovery steps
- ✅ **Lessons learned section**: Documented production experience

### v2.1
- ✅ Added agent-to-agent communication support
- ✅ Configurable allow/deny lists for inter-agent security
- ✅ Session visibility controls (`all`/`own`/`none`)
- ✅ New CLI flags: `--allow-agents`, `--deny-agents`, `--session-visibility`
- ✅ Enhanced collaboration workflows - task delegation between agents
- ✅ Updated documentation with communication examples
- ✅ Security hardening - explicit allow lists by default

### v2.0
- ✅ Fixed MEMORY.md missing issue
- ✅ Fixed IDENTITY.md variable expansion
- ✅ Added multi-Feishu account support
- ✅ Automatic config migration to multi-account format
- ✅ Enhanced validation with account checking
- ✅ Comprehensive documentation

### v1.0
- Basic agent creation
- Single Feishu account support
- Manual configuration required

## Related Files

- `scripts/create-agent-with-feishu.sh` - Main creation script (dedicated Feishu)
- `scripts/create-agent.sh` - Basic creation script
- `scripts/validate-agent.sh` - Validation script
- `scripts/delete-agent.sh` - Safe agent removal (v3.0+)
- `scripts/batch-create.sh` - Batch agent creation (v3.0+)
- `scripts/interactive-create.sh` - Interactive wizard
- `references/feishu-setup.md` - Feishu app setup guide
- `references/multi-agent-feishu.md` - Multi-agent architecture guide
- `references/config-template.json` - Configuration template
- `references/variable-expansion-fix.md` - Variable expansion technical details
- `references/user-notification-guide.md` - User communication templates
- `references/multi-agent-collaboration-best-practices.md` ⭐ **NEW** (v3.3) - 多 Agent 协作最佳实践
- `references/model-selection-guide.md` ⭐ **NEW** (v3.3) - AI 大模型选择指南
- `references/configure-agent-models.sh` ⭐ **NEW** (v3.3) - 批量模型配置脚本
- `references/UPDATE-SUMMARY-v3.3.md` ⭐ **NEW** - 更新总结
- `references/FINAL-UPDATE-SUMMARY-v3.3.md` ⭐ **NEW** - 完整更新报告

## Support

- **Documentation**: `/Users/your-username/.npm-global/lib/node_modules/openclaw/skills/agent-gener/README.md`
- **Issues**: Report via OpenClaw issue tracker
- **Community**: https://discord.com/invite/clawd
- **Hub Skills**: https://clawhub.ai
