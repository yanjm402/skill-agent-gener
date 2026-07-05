# Agent Generator Skill - Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [3.6.0] - 2026-07-05 - Versioned Snapshot of v3.5 + Backup Archives

**Archive Release** - Version bump only (no functional changes). Created to clearly separate "v3.5.0 published state (2026-06-09)" from "v3.6.0 onward (2026-07-05)". v3.5.0 packages and source preserved as backup for rollback reference.

### What's in v3.6.0
- **No code/script changes** from v3.5.0
- All deliverables are identical to v3.5.0 (same SKILL.md, same scripts, same docs, same per-OS packaging)

### Version bumps (this release)
- `skill.json`: `3.5.0` → `3.6.0`
- `SKILL.md`: frontmatter `version: 3.5.0` → `3.6.0`, `released: 2026-06-09` → `2026-07-05`
- `install.sh` / `update.sh` / `scripts/package-for-github.sh`: hard-coded `SKILL_VERSION="3.5.0"` → `"3.6.0"`
- `README.md` / `GITHUB-README.md`: top-of-file version tag updated
- `docs/INSTALLATION-GUIDE.md` / `docs/DOWNLOAD-GUIDE.md` / `docs/SECURITY-RELEASE-SOP.md`: version references updated
- New file: `RELEASE-3.6.0.md` (this release's notes)
- CHANGELOG.md: this section added at top

### Backup Archives (v3.5.0 preserved)
- **Source backup**: `~/.openclaw/workspace_dev/agent-gener-v3.5.0-backup-20260705/` (full copy)
- **Package archive**: `~/.openclaw/packages/v3.5.0-archive-20260705/` (all 4 v3.5.0 packages)
- Verification: `diff -rq agent-gener/ agent-gener-v3.5.0-backup-20260705/` returns no output (identical)

### Rollback Procedure (if needed)
```bash
# Restore v3.5.0 source
rm -rf ~/.openclaw/workspace_dev/agent-gener/
cp -r ~/.openclaw/workspace_dev/agent-gener-v3.5.0-backup-20260705/ \
      ~/.openclaw/workspace_dev/agent-gener/

# Restore v3.5.0 packages (overwrites v3.6.0 packages)
cp ~/.openclaw/packages/v3.5.0-archive-20260705/agent-gener-v3.5.0-* \
   ~/.openclaw/packages/
```

## [3.5.0] - 2026-06-09 - Enhanced UX + Validation + Security Hardened

**Major Release** - Production-validated enhancements with focus on usability, validation, and security. This release introduces the multi-OS bundle format (4 packages) and the pre-publish security scanner.

### Configuration Validation v2.0
- `scripts/validate-config.sh` v2.0: new `--fix`, `--recommend`, `--performance` modes
- Credential pre-check: automatic detection of invalid placeholders
- Auto-fix capability: creates missing `models.json` automatically

### Diagnostic Tool
- `scripts/diagnose.sh`: 8 categories and 29 automated health checks
- Pre-publish validation: detect config issues before deployment
- Network reachability: tests Feishu, OpenAI, ModelStudio connectivity

### Interactive Wizard v2.0
- `scripts/interactive-create.sh` v2.0: 7-step guided creation with mode selection, model picker, group routing, and communication config

### Team Templates (examples/)
- `examples/4-person-media-team/`: minimal team template
- `examples/6-person-tech-team/`: tech team with architect, coder, tester, ops
- `examples/customer-service-team/`: support team with KB, escalation
- Each includes `README.md` + `openclaw.json` + `setup.sh` (lean scope, no team-specific workflows)

### Video Tutorial Scripts (docs/video-scripts/)
- 01-create-first-agent.md (5-7 min)
- 02-multi-agent-collaboration.md
- 03-task-dispatch.md
- 04-differential-models.md

### Security Hardening
- `scripts/redact-secrets.sh`: pre-publish scanner with 8 security categories (appId, chat_id, open_id, appSecret, paths, names, API keys, IPs)
- `.gitignore`: prevent accidental credential commits
- `docs/SECURITY-RELEASE-SOP.md`: complete release security workflow
- `install.sh` integration: `--with-security-check` flag runs the scanner after install
- `package-for-github.sh` integration: auto-runs security check + examples validation + multi-OS bundle

### Documentation
- `docs/INSTALLATION-GUIDE.md` (multi-OS, 337 lines)
- `docs/SECURITY-RELEASE-SOP.md` v1.0
- `docs/video-scripts/` (4 episodes)
- `references/TROUBLESHOOTING.md` v1.1 (expanded troubleshooting guide)
- `references/PRODUCTION-OPTIMIZATIONS.md`
- `references/TASK-BOARD-GUIDE.md`

### Multi-OS Distribution
- `package-for-github.sh` now bundles 4 platform packages (macOS, Linux, Windows, source)
- Each platform package embeds its own `PLATFORM-README.md`
- `docs/DOWNLOAD-GUIDE.md` — 30-second OS-to-package decision

### Notes
- All sensitive values replaced with placeholders (verified 0 leaks via `redact-secrets.sh --strict`)
- Production-validated against 5-agent deployments

---

### New Features

#### Configuration Validation (v2.0)
- **`validate-config.sh` v2.0**: New `--fix`, `--recommend`, `--performance` modes
- **Credential pre-check**: Automatic detection of invalid placeholders (e.g., `…` masked secrets)
- **Performance checks**: Detect large bindings (>20), excessive agents (>15), suboptimal visibility settings
- **Auto-fix capability**: Creates missing `models.json` automatically

#### Diagnostic Tool
- **`diagnose.sh`**: 8-category, 29-item automated health check
- **Pre-publish validation**: Detect config issues, missing files, port conflicts
- **Network reachability**: Test feishu, OpenAI, ModelStudio connectivity
- **Memory index status**: Detect embedding quota exhaustion

#### Interactive Wizard (v2.0)
- **`interactive-create.sh` v2.0**: 7-step guided creation
- **Mode selection**: Interactive / Template deployment / Quick create
- **Model selection**: 5 role-recommended models with descriptions
- **Group routing config**: Inline group ID and requireMention settings
- **Communication config**: Pre-fill allow list from existing agents

#### Examples (3 Team Templates)
- **`examples/4-person-media-team/`**: Minimal team with main + manager + researcher + editor
- **`examples/6-person-tech-team/`**: Tech team with architect + coder + tester + ops
- **`examples/customer-service-team/`**: Support team with kb + escalation
- **Each includes**: README + openclaw.json + setup.sh

#### Video Tutorial Scripts
- **`docs/video-scripts/`**: 4 episode scripts (5-10 min each)
  - Episode 1: Create first agent
  - Episode 2: Multi-agent collaboration
  - Episode 3: Task dispatch mechanism
  - Episode 4: Differential model configuration

#### Security Hardening
- **`redact-secrets.sh`**: Pre-publish security scanner
  - 8 categories: appId, chat_id, open_id, appSecret, paths, names, API keys, IPs
  - 3 modes: check / strict / auto-fix
- **`.gitignore`**: Prevent accidental credential commits
- **`docs/SECURITY-RELEASE-SOP.md`**: Complete release security workflow

### Improvements

#### Documentation
- **`TROUBLESHOOTING.md` v1.1**: Expanded with 8 production case studies
- **Consolidated workflow docs**: QUICKSTART, multi-agent collaboration, model selection

#### Scripts
- **`redact-secrets.sh`**: 8-category security pre-check
- **`diagnose.sh`**: Unified health check across all configurations
- **`validate-config.sh` v2.0**: 3 new modes for granular validation

### Security
- All sensitive values (appId, appSecret, chat_id, open_id, user paths) replaced with placeholders
- Manual review confirmed: 0 leaked credentials in skill directory
- Strict pre-publish validation enforced

### Migration Notes
- No breaking changes from v3.4
- All v3.4 examples continue to work
- New `redact-secrets.sh --strict` recommended before any release

---

## v3.3.0 (2026-04-07) - Industry Templates Platform

**Major Release** - Universal multi-agent automation platform with industry-specific templates

### New Features

#### Industry Templates
- **10+ industry templates**: Education, e-commerce, healthcare, finance, legal, media, real estate, technology
- **Pre-configured teams**: Ready-to-deploy agent configurations for common scenarios
- **Customizable workflows**: Adapt to specific business processes
- **Best practices built-in**: Industry-standard workflows and quality gates

#### Template Examples
- **Education**: Course development team (6 agents), Student support team (4 agents)
- **E-commerce**: Marketing & promotion team (6 agents), Customer service team (4 agents)
- **Healthcare**: Health content team (5 agents) with medical review workflow
- **Finance**: Investment research team (5 agents) with compliance checks
- **Legal**: Legal research team (4 agents) with case management
- **Media**: Content production team (5 agents) for video/media production
- **Technology**: Product launch team (6 agents) with go-to-market workflow

#### Documentation
- **industry-templates.md**: Complete guide to all industry templates
- **Template matrix**: Compare templates by agents, workflow, complexity
- **Customization guide**: How to adapt templates to your needs
- **Extension guide**: How to create new industry templates

### Improvements

#### SKILL.md
- Added industry templates section
- Enhanced Step 7 with template selection guide
- Added template customization instructions

#### Flexibility
- Support for custom industries
- Template versioning system
- Community template contributions

### Breaking Changes

None - Backward compatible with v3.2

### Migration Guide

Existing v3.2 installations can use new industry templates:
```bash
# Select industry template
cp references/industry-templates/education-course.json team-config.json

# Customize and deploy
batch-create.sh --config team-config.json
generate-shared-knowledge-base.sh --team-config team-config.json
```

---

## v3.2.0 (2026-04-07) - Intelligent Knowledge Base Generation

**Major Release** - Context-aware shared knowledge base generation

### New Features

#### Intelligent Generation
- **generate-shared-knowledge-base.sh**: Generates customized knowledge base based on team configuration
- **Team type detection**: Adapts structure for content, development, research, marketing, etc.
- **Team size optimization**: Simplified for 2-3 agents, hierarchical for 10+ agents
- **Work mechanism adaptation**: Sequential, parallel, or hybrid workflows
- **Dynamic templates**: Team-specific templates and workflows

#### Team Configuration
- **team-config-example.json**: Content team example
- **team-config-dev-example.json**: Development team example
- **Custom sections**: board.md and tasks.md adapt to team needs
- **Automatic agent configuration**: All agents configured with correct access

#### Documentation
- **shared-knowledge-base-generator.md**: Complete guide for intelligent generation
- **6 team type templates**: Content, development, research, customer service, marketing, operations
- **Generation logic**: How team parameters map to structure

### Improvements

#### SKILL.md
- Updated Step 7 with intelligent generation option
- Added team configuration examples
- Enhanced documentation references

### Breaking Changes

None - Backward compatible with v3.1

### Migration Guide

Existing v3.1 installations can regenerate with team-specific configuration:
```bash
./generate-shared-knowledge-base.sh --team-config team-config.json
```

---

## v3.1.0 (2026-04-07) - Shared Knowledge Base Edition

**Major Release** - Complete multi-agent collaboration system

### New Features

#### Shared Knowledge Base
- **setup-shared-knowledge-base.sh**: One-command setup for shared collaboration
- **Task management scripts**: assign-task.sh, update-task.sh, notify-board.sh
- **Templates**: Research reports, drafts, code documentation
- **Task board**: tasks.md with real-time status tracking
- **Bulletin board**: board.md for team announcements

#### Documentation
- **shared-knowledge-base-setup.md**: Complete guide for collaboration setup
- **Five core mechanisms**: Task decomposition, parallel collaboration, information sharing, progress tracking, automatic coordination
- **Ultimate goal**: "Boss gives one requirement, team auto-completes"

### Improvements

#### SKILL.md
- Added Step 7: Shared knowledge base setup
- Enhanced design principles with automation goal
- Updated version history

#### Configuration
- Global memorySearch extraPaths for shared directory
- Per-agent shared directory access
- A2A communication enabled by default

### Breaking Changes

None - Backward compatible with v3.0

### Migration Guide

Existing v3.0 installations can add shared knowledge base:
```bash
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/setup-shared-knowledge-base.sh
```

---

## v3.0.0 (2026-04-07) - Production Hardened

**Major Release** - Based on production experience with 5-agent deployment

### New Features

#### Scripts
- **delete-agent.sh**: Safe agent removal with dry-run mode and automatic backup
  - Removes workspace, agent directory, credentials
  - Updates main config (accounts, bindings, agent list)
  - Creates backup before deletion
  - Dry-run mode to preview changes
  
- **batch-create.sh**: Create multiple agents at once
  - JSON configuration file
  - Supports all creation options per agent
  - Atomic operations with rollback on failure
  - Progress reporting and summary

#### Documentation
- **production-lessons-learned.md**: Real-world experience from 5-agent deployment
  - Architecture decisions and rationale
  - What worked well and what didn't
  - Security hardening tips
  - Operational procedures
  - Performance observations

- **batch-config-example.json**: Example batch configuration
  - Ready-to-use template
  - Annotated with explanations
  - Usage examples

### Improvements

#### SKILL.md Enhancements
- Added production architecture diagram (5-agent deployment)
- Real-world configuration examples from actual deployment
- Comprehensive lessons learned section
- Enhanced security considerations
- Improved testing checklist
- Better troubleshooting guide
- Updated version history

#### Security
- Default deny policy for new agents
- Explicit allowlists recommended
- Enhanced credential handling
- Better file permission documentation

#### Validation
- Added agentToAgent config checks
- Enhanced error messages
- Better reporting

### Bug Fixes

- Fixed variable expansion in all template files
- Corrected Feishu account naming consistency
- Improved error handling in creation scripts

### Breaking Changes

None - Backward compatible with v2.x

### Migration Guide

No migration needed. Existing agents continue to work.

To use new features:
```bash
# Validate existing agents with new checks
./validate-agent.sh --role <role> --verbose

# Use new delete script
./delete-agent.sh --role <old-agent> --dry-run

# Batch create new agents
./batch-create.sh --config agents-config.json
```

---

## v2.1.0 (2026-04-01) - Agent Collaboration

### New Features

- **Agent-to-Agent Communication**: Configurable inter-agent collaboration
  - `--allow-agents` flag for whitelisting
  - `--deny-agents` flag for blacklisting
  - `--session-visibility` for privacy control
  
- **Enhanced Security**: Explicit allow/deny lists
  - Default to secure configurations
  - Defense in depth approach

### Improvements

- Better documentation for communication patterns
- Security best practices added
- Communication matrix examples

---

## v2.0.0 (2026-03-15) - Multi-Feishu Support

### New Features

- **Multi-Feishu Account Support**: Each agent can have dedicated Feishu app
  - Automatic config migration from single to multi-account
  - Dedicated account per agent
  - Complete isolation

- **Fixed Critical Issues**:
  - MEMORY.md now automatically created
  - IDENTITY.md variables properly expanded
  - No more placeholder text

### Improvements

- Enhanced validation script
- Better error messages
- Comprehensive documentation
- Variable expansion using printf (no heredoc issues)

### Breaking Changes

Config format changed to support multiple accounts:

**Before (v1.x)**:
```json
{
  "channels": {
    "feishu": {
      "appId": "cli_xxx",
      "appSecret": "secret"
    }
  }
}
```

**After (v2.x)**:
```json
{
  "channels": {
    "feishu": {
      "accounts": {
        "default": {"appId": "cli_xxx", "appSecret": "secret"},
        "agent2-feishu-account": {"appId": "cli_yyy", "appSecret": "secret"}
      }
    }
  }
}
```

Migration is automatic during agent creation.

---

## v1.0.0 (2026-02-01) - Initial Release

### Features

- Basic agent creation script
- Single Feishu account support
- Manual configuration required
- Basic validation

### Limitations

- No MEMORY.md creation
- Variable expansion issues in IDENTITY.md
- Single Feishu account only
- Manual multi-agent setup

---

## Version Support

| Version | Supported | End of Life |
|---------|-----------|-------------|
| v3.x    | ✅ Yes    | -           |
| v2.x    | ✅ Yes    | 2026-06-01  |
| v1.x    | ❌ No     | 2026-03-01  |

## Upgrade Path

**From v1.x**: 
- Re-create agents with v3.x for multi-Feishu support
- Or manually migrate config to multi-account format

**From v2.x**:
- Direct upgrade, no changes needed
- Optional: Use new delete-agent.sh and batch-create.sh

**From v2.0.x to v2.1.x**:
- Direct upgrade, backward compatible

---

## Contributing

Report issues and contribute via OpenClaw project channels.

## Support

- Documentation: `/Users/your-username/.npm-global/lib/node_modules/openclaw/skills/agent-gener/README.md`
- Community: https://discord.com/invite/clawd
- Skills Hub: https://clawhub.ai
