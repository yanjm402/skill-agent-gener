# Agent Generator Skill v3.5.0

**Release Date**: 2026-06-09
**License**: MIT
**Platforms**: macOS 10.15+ / Linux / Windows (WSL 2 or Git Bash)

---

## 1. Choose Your Package

| OS | Download | Format | Size |
|---|---|---|---|
| macOS 10.15+ (Apple Silicon / Intel) | `agent-gener-v3.5.0-macos.tar.gz` | tar.gz | ~157 KB |
| Linux (Ubuntu/Debian/CentOS/Arch) | `agent-gener-v3.5.0-linux.tar.gz` | tar.gz | ~157 KB |
| Windows 10/11 (WSL 2 or Git Bash) | `agent-gener-v3.5.0-windows.zip` | zip | ~411 KB |
| Source code (any platform) | `agent-gener-v3.5.0-source.zip` | zip | ~401 KB |

> **Not sure which?** Run `uname -s` in a terminal (Windows: `ver` in PowerShell). See `docs/INSTALLATION-GUIDE.md` for the full multi-OS walkthrough.

---

## 2. Package Contents (identical features)

| Item | macOS | Linux | Windows | Source |
|---|---|---|---|---|
| Cross-platform scripts | Yes | Yes | Yes | Yes |
| `install.sh` + `update.sh` | Yes | Yes | Yes | Yes |
| `INSTALLATION-GUIDE.md` (top-level) | Yes | Yes | Yes | Yes |
| `PLATFORM-README.md` (platform-specific quick start) | macOS | Linux | Windows | generic |
| `SKILL.md` / `scripts/` / `references/` | Yes | Yes | Yes | Yes |

> **Bottom line**: All 4 packages contain the same skill. Pick the one matching your OS so the filename matches the user expectation; bash scripts run on all OSes that have a bash environment.

---

## 3. Quick Start (5 steps)

```bash
# 1. Download the matching package (see section 1)
# 2. Extract
tar -xzf agent-gener-v3.5.0-macos.tar.gz    # macOS / Linux
# unzip agent-gener-v3.5.0-windows.zip       # Windows

# 3. Enter the directory
cd agent-gener-v3.5.0

# 4. Install (with built-in security pre-check)
./install.sh --with-security-check

# 5. Restart OpenClaw
openclaw gateway restart
```

Verify:

```bash
bash scripts/diagnose.sh                       # 8 categories, 29 checks
bash scripts/validate-config.sh --all         # credential + config preflight
bash scripts/interactive-create.sh -n         # dry-run interactive wizard
```

---

## 4. What's New in v3.5.0

### Configuration Validation v2.0

- `scripts/validate-config.sh` v2.0 with `--fix` / `--recommend` / `--performance` modes
- Automatic detection of invalid credential placeholders (e.g. `cli_xxxx_<role>` is OK; empty strings fail)
- Auto-creates missing `models.json` per agent

### Diagnostic Tool

- `scripts/diagnose.sh`: 8 categories and 29 automated checks
- Pre-publish validation: catches configuration issues before deployment
- Network reachability: tests Feishu, OpenAI, ModelStudio connectivity

### Interactive Wizard v2.0

- `scripts/interactive-create.sh` v2.0: 7-step guided creation
- Mode selection / role picker / model picker / group routing / agentToAgent ACL prefill

### Team Templates

- `examples/4-person-media-team/` — minimal team template (main + manager + researcher + editor)
- `examples/6-person-tech-team/` — tech team (architect + coder + tester + ops)
- `examples/customer-service-team/` — support team with KB and escalation
- Each includes `README.md` + `configs/openclaw.json` + `scripts/setup.sh`

### Video Tutorial Scripts

- `docs/video-scripts/01-create-first-agent.md` (5-7 min)
- `docs/video-scripts/02-multi-agent-collaboration.md`
- `docs/video-scripts/03-task-dispatch.md`
- `docs/video-scripts/04-differential-models.md`

### Security Hardening

- `scripts/redact-secrets.sh`: Pre-publish scanner with 8 security categories
  - Feishu appId / chat_id / open_id / appSecret / paths / names / API keys / IPs
- `.gitignore`: prevent accidental credential commits
- `docs/SECURITY-RELEASE-SOP.md`: complete release security workflow
- `install.sh --with-security-check` flag: runs the scanner after install
- `package-for-github.sh` integrates the scanner + auto-validates examples

### Documentation

- `docs/INSTALLATION-GUIDE.md` v3.5.0 (multi-OS, 337 lines)
- `docs/SECURITY-RELEASE-SOP.md` v1.0
- `docs/video-scripts/` (4 episodes)
- `references/TROUBLESHOOTING.md` v1.1 (expanded case library)
- `references/PRODUCTION-OPTIMIZATIONS.md`
- `references/TASK-BOARD-GUIDE.md`

---

## 5. Changes from v3.4

- Renamed artifact to v3.5 (production-validated)
- 7 new scripts: `validate-config.sh` v2, `diagnose.sh`, `redact-secrets.sh`, `interactive-create.sh` v2, etc.
- Added `examples/` directory with 3 team templates (lean scope, no team-specific workflows)
- Added `docs/video-scripts/` with 4 episode scripts
- Added `docs/SECURITY-RELEASE-SOP.md`
- Added `.gitignore` for credential safety
- `install.sh`: added `--with-security-check` flag
- `package-for-github.sh`: auto-runs security check + examples validation + multi-OS bundle
- All sensitive values replaced with placeholders (verified 0 leaks via `redact-secrets.sh --strict`)

---

## 6. Migration from v3.4

- No breaking changes for existing agents
- All v3.4 examples continue to work
- Recommended: run `validate-config.sh --all` to leverage new validation

---

## 7. Documentation Map

| Document | Purpose |
|---|---|
| `README.md` | Project overview |
| `SKILL.md` | Main skill specification |
| `CHANGELOG.md` | Version history |
| `GITHUB-README.md` | GitHub repository landing page |
| `docs/INSTALLATION-GUIDE.md` | Multi-OS install walkthrough |
| `docs/DOWNLOAD-GUIDE.md` | Package selection 30-second decision |
| `docs/SECURITY-RELEASE-SOP.md` | Pre-publish security SOP |
| `docs/video-scripts/` | Video tutorial scripts |
| `references/QUICKSTART.md` | 5-minute quick start |
| `references/TROUBLESHOOTING.md` | Common problems and fixes |
| `references/multi-agent-feishu.md` | Feishu multi-account setup |
| `references/TROUBLESHOOTING.md` | Case library |

---

## 8. Support

- GitHub Issues: report at `https://github.com/openclaw/skill-agent-gener/issues`
- OpenClaw Docs: `https://docs.openclaw.ai`

---

## 9. License

MIT License — see `LICENSE` file for details.
