# Agent Generator Skill for OpenClaw

[![Version](https://img.shields.io/badge/version-3.6.0-blue.svg)](https://github.com/openclaw/skill-agent-gener/releases)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![OpenClaw](https://img.shields.io/badge/OpenClaw-Skill-orange.svg)](https://openclaw.ai)
[![Platforms](https://img.shields.io/badge/platforms-macOS%20%7C%20Linux%20%7C%20Windows-lightgrey.svg)](#-download-by-operating-system)

**Create production-ready multi-agent teams for OpenClaw with automated collaboration workflows.**

---

## ⚡ 30-Second Decision: Which Package Do I Download?

| Your OS | Download | Size |
|---|---|---|
| 🍎 **macOS** 10.15+ (incl. M1/M2/M3) | [`agent-gener-v3.6.0-macos.tar.gz`](../../releases/download/v3.6.0/agent-gener-v3.6.0-macos.tar.gz) | ~161 KB |
| 🐧 **Linux** (Ubuntu/Debian/CentOS/Arch/...) | [`agent-gener-v3.6.0-linux.tar.gz`](../../releases/download/v3.6.0/agent-gener-v3.6.0-linux.tar.gz) | ~159 KB |
| 🪟 **Windows** 10/11 | [`agent-gener-v3.6.0-windows.zip`](../../releases/download/v3.6.0/agent-gener-v3.6.0-windows.zip) | ~213 KB |
| 🛠 **Want source code** (any OS) | [`agent-gener-v3.6.0-source.zip`](../../releases/download/v3.6.0/agent-gener-v3.6.0-source.zip) | ~205 KB |

> 🤔 **Not sure which?** Run the 30-second OS check:
>
> ```bash
> # macOS / Linux: in Terminal    |   Windows: in PowerShell
> uname -s                         |   ver
> # "Darwin" = macOS                 "Microsoft Windows" = Windows
> # "Linux"   = Linux
> ```
>
> Still confused? **Read the full guide:** [docs/DOWNLOAD-GUIDE.md](docs/DOWNLOAD-GUIDE.md) — covers size, content differences, "I downloaded the wrong one" fixes, and more.

---

## 💡 Why 4 Packages?

They're **functionally identical** — same scripts, same docs, same features. The differences:

- **Compression format** (`.tar.gz` for macOS/Linux, `.zip` for Windows/source)
- **Embedded PLATFORM-README.md** (each package has its own platform-specific quick-start as the first file you read)
- **Filenames are typed** so you and your teammates can tell at a glance which was downloaded for which OS

✅ **Bottom line**: pick the one matching your OS. If you grab the wrong one, it'll still work — bash scripts are cross-platform — but the file name will look confusing.

---

## 🚀 Quick Start (3 Steps)

### Step 1: Download

```bash
# macOS
curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.6.0/agent-gener-v3.6.0-macos.tar.gz

# Linux
curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.6.0/agent-gener-v3.6.0-linux.tar.gz

# Windows (in WSL or Git Bash)
curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.6.0/agent-gener-v3.6.0-windows.zip
```

### Step 2: Extract & Install

```bash
# macOS / Linux
tar -xzf agent-gener-v3.6.0-macos.tar.gz
cd agent-gener-v3.6.0
./install.sh --with-security-check

# Windows (WSL or Git Bash)
unzip agent-gener-v3.6.0-windows.zip
cd agent-gener-v3.6.0
bash install.sh --with-security-check
```

### Step 3: Create Your First Agent

```bash
# Interactive wizard (recommended for new users)
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/interactive-create.sh

# OR direct command
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_your_app_id \
  --feishu-app-secret your_app_secret

# Validate + diagnose
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-config.sh --all
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh

# Restart Gateway
openclaw gateway restart
```

---

## 💻 Platform-Specific Guides

### 🍎 macOS
- **Requirements**: macOS 10.15+, built-in bash 3.2+
- **Install**: `tar -xzf ... && ./install.sh`
- **Verify**: `~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh`
- **Full guide**: [INSTALLATION-GUIDE.md § macOS](docs/INSTALLATION-GUIDE.md#-macos-安装)

### 🐧 Linux
- **Requirements**: bash 4+/5+, python3
- **Install**: `tar -xzf ... && ./install.sh`
- **Distros tested**: Ubuntu 20.04+, Debian 11+, CentOS 8+
- **Full guide**: [INSTALLATION-GUIDE.md § Linux](docs/INSTALLATION-GUIDE.md#-linux-安装)

### 🪟 Windows
- **Requirements**: WSL 2 (recommended) or Git Bash
- **PowerShell not supported** — use one of the above bash environments
- **Install path**: Inside WSL: `wsl --install` then follow Linux steps
- **Full guide**: [INSTALLATION-GUIDE.md § Windows](docs/INSTALLATION-GUIDE.md#-windows-安装)

### 🛠️ Developers
- **Source install**: `git clone https://github.com/openclaw/skill-agent-gener.git`
- **Pre-publish check**: `./scripts/redact-secrets.sh --strict`
- **Full guide**: [INSTALLATION-GUIDE.md § Developer](docs/INSTALLATION-GUIDE.md#-开发者安装任何平台)

---

## ✨ Features

### 🎯 Core Capabilities

- **Independent Agents**: Each agent has its own workspace, memory, and configuration
- **Dedicated Feishu Apps**: Complete isolation with multi-account Feishu support
- **Multi-Agent Collaboration**: Built-in task dispatch and coordination mechanisms
- **Shared Knowledge Base**: Automated team collaboration with tasks.md kanban board
- **Production-Ready**: Battle-tested with 6-agent deployments
- **Security Hardened**: Pre-publish credential scanner

### 🆕 What's New in v3.6

- ✅ **`validate-config.sh` v2.0** — `--fix` / `--recommend` / `--performance` modes
- ✅ **`diagnose.sh`** — 8-category, 29-item automated health check
- ✅ **`redact-secrets.sh`** — Pre-publish credential scanner (8 categories)
- ✅ **`interactive-create.sh` v2.0** — 7-step guided wizard
- ✅ **3 ready-to-deploy examples** — 4-person media / 6-person tech / customer-service
- ✅ **4 video tutorial scripts** — for content creators
- ✅ **`SECURITY-RELEASE-SOP.md`** — Complete release security workflow
- ✅ **Per-platform installers** — macOS, Linux, Windows, source

### 📦 What's Included

| Component | Description |
|-----------|-------------|
| **Creation Scripts** | `create-agent-with-feishu.sh`, `batch-create.sh`, `interactive-create.sh` |
| **Validation Tools** | `validate-agent.sh`, `validate-config.sh` (v2.0), `diagnose.sh` |
| **Security** | `redact-secrets.sh` (8-category credential scanner) |
| **Management** | `delete-agent.sh`, `update.sh` |
| **Collaboration** | `setup-shared-knowledge-base.sh`, `generate-shared-knowledge-base.sh` |
| **Documentation** | 20+ reference guides, 3 team templates, 4 video scripts |
| **Installers** | `install.sh` (with `--with-security-check`), per-platform archives |

---

## 📖 Documentation

### Getting Started

| Guide | Description |
|-------|-------------|
| [INSTALLATION-GUIDE.md](docs/INSTALLATION-GUIDE.md) | **Multi-OS installation (macOS/Linux/Windows)** |
| [QUICKSTART.md](references/QUICKSTART.md) | 5-minute quick start |
| [SKILL.md](SKILL.md) | Complete skill documentation |
| [Feishu Setup](references/feishu-setup.md) | How to create Feishu apps |

### Advanced Topics

| Guide | Description |
|-------|-------------|
| [Multi-Agent Collaboration](references/multi-agent-collaboration-best-practices.md) | Production collaboration patterns |
| [Model Selection](references/model-selection-guide.md) | AI model recommendations by role |
| [Industry Templates](references/industry-templates.md) | Pre-configured team templates |
| [Troubleshooting](references/TROUBLESHOOTING.md) | Common issues and solutions |
| [Security SOP](docs/SECURITY-RELEASE-SOP.md) | Pre-publish security workflow |

### Examples

| Example | Team Size | Use Case |
|---------|-----------|----------|
| [examples/4-person-media-team/](examples/4-person-media-team/) | 4 agents | Minimal team (main + manager + researcher + editor) |
| [examples/6-person-tech-team/](examples/6-person-tech-team/) | 6 agents | Tech team with architect, coder, tester, ops |
| [examples/customer-service-team/](examples/customer-service-team/) | 4 agents | Support team with kb, escalation |

### Video Tutorials

| Episode | Title | Duration |
|---------|-------|----------|
| [01](docs/video-scripts/01-create-first-agent.md) | Create your first agent | 5-7 min |
| [02](docs/video-scripts/02-multi-agent-collaboration.md) | Multi-agent collaboration | 8-10 min |
| [03](docs/video-scripts/03-task-dispatch.md) | Task dispatch mechanism | 6-8 min |
| [04](docs/video-scripts/04-differential-models.md) | Differential model configuration | 6-8 min |

---

## 🔧 Scripts Reference (v3.6)

| Script | Purpose | v3.6 Note |
|--------|---------|----------|
| `create-agent-with-feishu.sh` | Create agent with dedicated Feishu app | |
| `create-agent.sh` | Create agent (bind Feishu later) | |
| `batch-create.sh` | Create multiple agents at once | |
| `interactive-create.sh` | **7-step interactive wizard** | 🆕 v2.0 |
| `validate-agent.sh` | Validate agent configuration | |
| `validate-config.sh` | **Multi-mode config validator** | 🆕 v2.0 |
| `diagnose.sh` | **8-category health check** | 🆕 |
| `redact-secrets.sh` | **Pre-publish credential scanner** | 🆕 |
| `delete-agent.sh` | Safely remove an agent | |
| `update.sh` | Update skill to latest version | |
| `setup-shared-knowledge-base.sh` | Setup team collaboration | |
| `configure-agent-models.sh` | Configure models per agent | |
| `package-for-github.sh` | **Per-platform packaging** | 🆕 v3.6 |

---

## 📋 Requirements

- **OpenClaw**: v1.0.0 or higher
- **Node.js**: v18+ (for OpenClaw)
- **Bash**: 3.2+ (macOS default) or 4+/5+ (Linux)
- **Python 3**: For JSON validation
- **Git**: For cloning and updates
- **Feishu App**: For production deployments (create at https://open.feishu.cn)
- **Windows users**: WSL 2 or Git Bash required (PowerShell not supported)

---

## 🛠️ Development

### Local Install

```bash
git clone https://github.com/openclaw/skill-agent-gener.git
cd skill-agent-gener
./install.sh --with-security-check
```

### Pre-Publish Workflow

```bash
# 1. Run security check
./scripts/redact-secrets.sh --strict

# 2. Validate all examples
./scripts/validate-config.sh --all

# 3. Run diagnostics
./scripts/diagnose.sh

# 4. Create per-platform packages
./scripts/package-for-github.sh
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run `redact-secrets.sh --strict` and `validate-config.sh --all`
5. Submit a pull request

---

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

---

## 🤝 Support

- **Documentation**: See `SKILL.md`, `references/`, and `docs/`
- **Installation Guide**: [docs/INSTALLATION-GUIDE.md](docs/INSTALLATION-GUIDE.md)
- **Issues**: [GitHub Issues](https://github.com/openclaw/skill-agent-gener/issues)
- **Community**: [OpenClaw Discord](https://discord.com/invite/clawd)
- **Skills Hub**: [ClawHub](https://clawhub.ai)

---

## 📊 Version History

| Version | Release Date | Key Features |
|---------|--------------|--------------|
| **v3.6.0** | **2026-07-05** | **Versioned snapshot of v3.5 (no functional changes) + v3.5 backup archives** |
| v3.5.0 | 2026-06-09 | UX enhancement, validation, security hardening, multi-OS installers (archived) |
| v3.4.0 | 2026-04-10 | GitHub packaging, install/update scripts |
| v3.3.0 | 2026-04-07 | Industry templates, model selection |
| v3.2.0 | 2026-04-07 | Intelligent knowledge base generation |
| v3.1.0 | 2026-04-07 | Shared knowledge base |
| v3.0.0 | 2026-04-07 | Production hardened, batch operations |

See [CHANGELOG.md](CHANGELOG.md) for full history.

---

**Made with ❤️ for the OpenClaw community**
