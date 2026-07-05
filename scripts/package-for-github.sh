#!/bin/bash

# =============================================================================
# Agent Generator Skill - GitHub Package Script
# =============================================================================
# 
# This script prepares the skill for GitHub release by:
# 1. Creating a clean copy without development files
# 2. Generating release notes
# 3. Creating a distributable archive
#
# Usage:
#   ./package-for-github.sh               # Package current version
#   ./package-for-github.sh --version v3.4.0  # Package specific version
#   ./package-for-github.sh --dry-run     # Preview without creating files
#
# =============================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
PACKAGE_DIR="/tmp/agent-gener-package-$$"
OUTPUT_DIR="$HOME/.openclaw/packages"

# Auto-detect version from SKILL.md frontmatter (single source of truth)
# Falls back to 3.6.0 if not found
SKILL_VERSION="3.6.0"
if [ -f "$SKILL_DIR/SKILL.md" ]; then
    _detected_version=$(head -20 "$SKILL_DIR/SKILL.md" | grep -i '^version:' | sed 's/.*[Vv]ersion:[[:space:]]*//' | tr -d '\r' | head -1)
    if [ -n "$_detected_version" ]; then
        # Normalize: "v3.5.0" -> "3.5.0"
        SKILL_VERSION="${_detected_version#v}"
        echo "[VERSION] Auto-detected from SKILL.md: $SKILL_VERSION" >&2
    fi
fi

# Parse arguments
DRY_RUN=false
CUSTOM_VERSION=""
SKIP_SECURITY=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --version)
            CUSTOM_VERSION="$2"
            shift 2
            ;;
        --skip-security-check)
            SKIP_SECURITY=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --dry-run              Preview packaging without creating files"
            echo "  --version VER          Override version number"
            echo "  --skip-security-check  Skip redact-secrets.sh check (NOT recommended)"
            echo "  -h, --help             Show this help message"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

if [ -n "$CUSTOM_VERSION" ]; then
    SKILL_VERSION="$CUSTOM_VERSION"
fi

# Helper functions
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_verbose() {
    if [ "$VERBOSE" = true ]; then
        echo -e "${BLUE}[VERBOSE]${NC} $1"
    fi
}

# Platform definitions
# Each platform: <id>:<human-name>:<archive-ext>
PLATFORMS=(
    "macos:macOS:.tar.gz"
    "linux:Linux:.tar.gz"
    "windows:Windows:.zip"
)
SOURCE_EXT=".zip"

# Detect current host platform
detect_current_platform() {
    local uname_s=$(uname -s 2>/dev/null || echo "Unknown")
    case "$uname_s" in
        Darwin*) echo "macos" ;;
        Linux*)  echo "linux" ;;
        MINGW*|CYGWIN*|MSYS*) echo "windows" ;;
        *) echo "unknown" ;;
    esac
}

# Pre-packaging security check
run_security_check() {
    if [ "$SKIP_SECURITY" = true ]; then
        log_warning "Skipping security check (--skip-security-check)"
        return 0
    fi

    log_info "Running pre-packaging security check..."

    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would run: $SCRIPT_DIR/redact-secrets.sh --strict"
        return 0
    fi

    local redact_script="$SCRIPT_DIR/redact-secrets.sh"
    if [ ! -f "$redact_script" ]; then
        log_error "redact-secrets.sh not found at $redact_script"
        log_error "Cannot verify package is safe to publish!"
        exit 1
    fi

    if bash "$redact_script" --strict 2>&1 | tail -15; then
        log_success "Pre-packaging security check passed"
    else
        log_error "Pre-packaging security check FAILED"
        log_error "Fix all critical issues before packaging."
        log_error "Use --skip-security-check to override (NOT recommended)."
        exit 1
    fi
}

# Generate platform-specific README and embed into package
generate_platform_readme() {
    local platform_id="$1"  # macos | linux | windows
    local human_name="$2"
    local out_file="$3"

    case "$platform_id" in
        macos)
            cat > "$out_file" << PLATFORM_EOF
# Agent Generator Skill - macOS 安装指南

> **本包适用**：macOS 10.15 (Catalina) 及以上用户（含 Apple Silicon M1/M2/M3 和 Intel）
> **包大小**：~157 KB
> **发布日期**：v${SKILL_VERSION}

---

## 🧭 为什么下载这个包？

GitHub Release 页面一共有 **4 个平台包**，macOS 用户请选本包：

| 包 | 适用 |
|---|---|
| 🍎 **agent-gener-v${SKILL_VERSION}-macos.tar.gz** | ✅ **你（macOS）** |
| 🐧 **agent-gener-v${SKILL_VERSION}-linux.tar.gz** | Linux 用户 |
| 🪟 **agent-gener-v${SKILL_VERSION}-windows.zip** | Windows 用户 |
| 🛠 **agent-gener-v${SKILL_VERSION}-source.zip** | 想看/改源码的开发者 |

**如果不小心下错了怎么办？**

- 下到 Linux 包：在 macOS 上能正常解包和用，但文件名带 `linux` 容易混淆，建议删了重下 macOS 包。
- 下到 Windows 包：也能解压，但 macOS 自带 `unzip` 不一定带，可能要先 `brew install unzip` 或用 `tar` 替代。
- 下到 source 包：实质上内容与 macOS 包相同，只是 zip 格式——可以使用，但没必要。

---

## 📋 系统要求

- **macOS**: 10.15 (Catalina) 或更高
- **bash**: 3.2+（macOS 自带，无需安装）
- **OpenClaw**: 已全局安装（`npm install -g openclaw`）
- **python3**: 用于 JSON 验证（macOS 自带 python3；如未装：`brew install python3`）

---

## 🚀 快速安装（5 分钟）

```bash
# 1. 解压到任意目录（比如 ~/Downloads）
tar -xzf agent-gener-v${SKILL_VERSION}-macos.tar.gz
cd agent-gener-v${SKILL_VERSION}

# 2. 运行安装（推荐带安全预检）
./install.sh --with-security-check

# 3. 重启 OpenClaw
openclaw gateway restart
```

✅ **安装完成！** 技能已部署到 `~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/`。

---

## ✅ 安装验证

```bash
# 跑诊断（应 25+/29 通过）
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh

# 跑配置预检
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-config.sh --all
```

---

## 🎯 创建第一个 Agent

```bash
# 推荐：交互式向导（零基础友好）
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/interactive-create.sh

# 或直接命令
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_your_app_id \
  --feishu-app-secret your_app_secret
```

---

## 💡 macOS 常见问题

### Q: macOS 自带 bash 是 3.2，够用吗？
A: **够用。** 本技能脚本最低要求 bash 3.2+。

### Q: 出现 "Permission denied" 怎么办？
A: `chmod +x scripts/*.sh` 后重试。

### Q: Apple Silicon (M1/M2/M3) 有兼容性问题吗？
A: **没有。** 技能脚本是纯 bash，无原生二进制。OpenClaw 本身需 Node.js 18+，正常支持 arm64。

### Q: 如何卸载？
A: `rm -rf ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener`

### Q: 需要 sudo 吗？
A: **不需要。** 整个安装流程都在 `~/.npm-global/`（npm 全局目录）和 `~/` 下，不需要管理员权限。

---

## 📚 详细文档（本包内）

- **完整文档**：`SKILL.md`（技能主文档）
- **快速上手**：`references/QUICKSTART.md`
- **故障排查**：`references/TROUBLESHOOTING.md`
- **多 Agent 协作**：`references/multi-agent-collaboration-best-practices.md`
- **模型选型**：`references/model-selection-guide.md`
- **完整安装指南**：`INSTALLATION-GUIDE.md`
- **视频教程脚本**：`docs/video-scripts/`
PLATFORM_EOF
            ;;
        linux)
            cat > "$out_file" << PLATFORM_EOF
# Agent Generator Skill - Linux 安装指南

> **本包适用**：Linux 桌面/服务器用户（Ubuntu/Debian/CentOS/Arch/Fedora 等）
> **包大小**：~157 KB
> **发布日期**：v${SKILL_VERSION}

---

## 🧭 为什么下载这个包？

GitHub Release 页面一共有 **4 个平台包**，Linux 用户请选本包：

| 包 | 适用 |
|---|---|
| 🍎 **agent-gener-v${SKILL_VERSION}-macos.tar.gz** | macOS 用户 |
| 🐧 **agent-gener-v${SKILL_VERSION}-linux.tar.gz** | ✅ **你（Linux）** |
| 🪟 **agent-gener-v${SKILL_VERSION}-windows.zip** | Windows 用户 |
| 🛠 **agent-gener-v${SKILL_VERSION}-source.zip** | 想看/改源码的开发者 |

**如果不小心下错了怎么办？**

- 下到 macOS 包：脚本完全跨平台兼容，能正常用，但文件名带 `macos` 容易混淆，建议删了重下 Linux 包。
- 下到 Windows 包：也能用 Linux 跑，但 zip 包无 PLATFORM-README，没有 Linux 专属提示。
- 下到 source 包：实质相同，只是 zip 格式——可以用，但没必要。

---

## 📋 系统要求

- **OS**: Ubuntu 20.04+ / Debian 11+ / CentOS 8+ / RHEL 8+ / Arch / Fedora 35+ / 其他主流发行版
- **bash**: 4+ 或 5+（绝大多数现代发行版默认）
- **OpenClaw**: 已全局安装（`npm install -g openclaw`）
- **python3**: 用于 JSON 验证

---

## 🚀 快速安装（5 分钟）

```bash
# 1. 解压到任意目录（比如 ~/Downloads）
tar -xzf agent-gener-v${SKILL_VERSION}-linux.tar.gz
cd agent-gener-v${SKILL_VERSION}

# 2. 运行安装（推荐带安全预检）
./install.sh --with-security-check

# 3. 重启 OpenClaw
openclaw gateway restart
```

✅ **安装完成！** 技能已部署到 `~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/`。

---

## ✅ 安装验证

```bash
# 跑诊断（应 25+/29 通过）
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh

# 跑配置预检
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-config.sh --all
```

---

## 🎯 创建第一个 Agent

```bash
# 推荐：交互式向导（零基础友好）
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/interactive-create.sh

# 或直接命令
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_your_app_id \
  --feishu-app-secret your_app_secret
```

---

## 💡 Linux 常见问题

### Q: 不同发行版的 bash 路径？
A: 几乎都是 `/bin/bash` 或 `/usr/bin/bash`，脚本自动适配。

### Q: 缺 jq 怎么办？
A:
- **Ubuntu / Debian**: `sudo apt install jq`
- **CentOS / RHEL**: `sudo yum install jq`
- **Arch**: `sudo pacman -S jq`
- **Fedora**: `sudo dnf install jq`

### Q: SELinux 拦截脚本执行？
A: 跑 `sudo chcon -t bin_t ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/*.sh`

### Q: 没有 systemd，gateway 怎么管理？
A: 用 `openclaw gateway start|stop|restart|status`，脚本自己处理进程。

### Q: 服务器无 GUI，跑得起来吗？
A: **可以。** 技能用纯 bash，无 GUI 依赖。飞书 WebSocket 连接也支持后台跑。

---

## 📚 详细文档（本包内）

- **完整文档**：`SKILL.md`（技能主文档）
- **快速上手**：`references/QUICKSTART.md`
- **故障排查**：`references/TROUBLESHOOTING.md`
- **多 Agent 协作**：`references/multi-agent-collaboration-best-practices.md`
- **模型选型**：`references/model-selection-guide.md`
- **完整安装指南**：`INSTALLATION-GUIDE.md`
- **视频教程脚本**：`docs/video-scripts/`
PLATFORM_EOF
            ;;
        windows)
            cat > "$out_file" << PLATFORM_EOF
# Agent Generator Skill - Windows 安装指南

> **本包适用**：Windows 10/11 用户（需启用 WSL 或安装 Git Bash）
> **包大小**：~198 KB
> **发布日期**：v${SKILL_VERSION}

---

## ⚠️ 重要前提（请先读完）

agent-gener 是 **bash 脚本工具**，**Windows 原生 PowerShell 不支持**。

你需要在 Windows 上先准备 **一个 bash 环境**，二选一：

| 方案 | 推荐度 | 何时选 |
|------|--------|--------|
| **WSL 2**（推荐） | ⭐⭐⭐⭐⭐ | Windows 10/11 用户首选 |
| **Git Bash** | ⭐⭐⭐⭐ | 不想装 WSL 的用户 |
| **Cygwin** | ⭐⭐ | 高级用户/特殊需要 |

> 💡 **不确定选哪个？**
> - 你是 Windows 11 + 想长期用 → 选 **WSL 2**
> - 你是 Windows 10 + 偶尔用 → 选 **Git Bash**（小、快、不重启）
> - 你有特殊兼容需求 → 用 **Cygwin**

---

## 🧭 为什么下载这个包？

GitHub Release 页面一共有 **4 个平台包**，Windows 用户请选本包：

| 包 | 适用 |
|---|---|
| 🍎 **agent-gener-v${SKILL_VERSION}-macos.tar.gz** | macOS 用户 |
| 🐧 **agent-gener-v${SKILL_VERSION}-linux.tar.gz** | Linux 用户 |
| 🪟 **agent-gener-v${SKILL_VERSION}-windows.zip** | ✅ **你（Windows）** |
| 🛠 **agent-gener-v${SKILL_VERSION}-source.zip** | 想看/改源码的开发者 |

**如果不小心下错了怎么办？**

- 下到 Linux 包：在 WSL/Git Bash 中也能用，但脚本设计偏向 Linux，无 Windows 路径说明。
- 下到 macOS 包：脚本跨平台，但 `tar.gz` 在 Git Bash 不自带 `tar`（虽然 Windows 10+ 自带 tar.exe）。
- 下到 source 包：实质相同，只是 zip 格式——可以用，但没必要。

---

## 📋 系统要求

- **OS**: Windows 10 (1809+) 或 Windows 11
- **bash 环境**: WSL 2 或 Git Bash 或 Cygwin
- **OpenClaw**: `npm install -g openclaw`（在 WSL 或 Git Bash 里装）
- **python3**: 用于 JSON 验证

---

## 🚀 安装步骤（5-10 分钟）

### 步骤 A：准备 bash 环境（只做一次）

#### 方案 1：WSL 2（推荐）

```powershell
# PowerShell 管理员模式
wsl --install
# 重启后设置用户名/密码
wsl --set-default-version 2
```

#### 方案 2：Git Bash

下载 [Git for Windows](https://gitforwindows.org/)，运行安装包，安装时勾选：
- ✅ "Git from the command line and also from 3rd-party software"
- ✅ "Use the nano default editor"

---

### 步骤 B：在 bash 环境里解压 + 安装

打开 **WSL 终端** 或 **Git Bash**，然后跑：

```bash
# 1. 切换到下载目录（根据实际修改）
cd /mnt/c/Users/<你的用户名>/Downloads   # WSL
# 或
cd /c/Users/<你的用户名>/Downloads       # Git Bash

# 2. 解压
unzip agent-gener-v${SKILL_VERSION}-windows.zip
cd agent-gener-v${SKILL_VERSION}

# 3. 运行安装（推荐带安全预检）
./install.sh --with-security-check
```

---

### 步骤 C：在 PowerShell 中重启 OpenClaw（关键！）

> ⚠️ **重要**：OpenClaw 的 gateway 服务在 Windows 上需要在 PowerShell 跑（不用 WSL），否则飞书连接会出问题。

回到 **PowerShell（普通模式，无需管理员）**：

```powershell
# 在 PowerShell 中重启 OpenClaw（Windows 版）
openclaw gateway restart
```

---

### 步骤 D：回到 bash 环境跑验证

```bash
# 在 WSL / Git Bash 中
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-config.sh --all
```

---

## 🎯 创建第一个 Agent

```bash
# 推荐：交互式向导（零基础友好）
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/interactive-create.sh

# 或直接命令
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_your_app_id \
  --feishu-app-secret your_app_secret
```

---

## 💡 Windows 特定问题

### Q: Git Bash 跑 install.sh 报 "Permission denied"
A: `bash install.sh`（不用 `./install.sh`）

### Q: WSL 中 openclaw 找不到
A: WSL 中要独立装：`npm install -g openclaw`

### Q: 飞书 WebSocket 在 WSL 中断连
A: WSL2 网络栈有时不稳定。**建议：脚本和 agent 创建在 Git Bash 中跑，gateway 在 PowerShell 跑**（混合用）。

### Q: 脚本从 Windows 编辑后跑报错
A: CRLF 换行符问题。修：`dos2unix scripts/*.sh` 或 `sed -i 's/\r$//' scripts/*.sh`

### Q: PowerShell 中能跑 agent-gener 的脚本吗？
A: **不能。** 全部脚本是 bash 写的，PowerShell 调用会语法错误。务必在 WSL 或 Git Bash 中跑。

### Q: 有没有"原生 Windows 版本"计划？
A: 目前没有。bash 是 agent-gener 的设计目标，移植到 PowerShell 会丧失很多功能（如 `set -e`、`BASH_VERSINFO` 等）。

---

## 🚪 PowerShell ↔ WSL/Git Bash 互调

### 在 PowerShell 中调用 WSL 跑 agent-gener

```powershell
wsl bash -c "~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh"
```

### 在 WSL 中调用 Windows 资源管理器

```bash
explorer.exe .   # 在当前目录打开 Windows 资源管理器
```

---

## 📚 详细文档（本包内）

- **完整文档**：`SKILL.md`（技能主文档）
- **快速上手**：`references/QUICKSTART.md`
- **故障排查**：`references/TROUBLESHOOTING.md`
- **多 Agent 协作**：`references/multi-agent-collaboration-best-practices.md`
- **完整安装指南**：`INSTALLATION-GUIDE.md`（含 WSL 详细步骤）
- **视频教程脚本**：`docs/video-scripts/`
PLATFORM_EOF
            ;;
    esac
}

# Create platform-specific archives
create_platform_archives() {
    log_info "Creating per-platform archives..."

    local created_files=()

    for platform_def in "${PLATFORMS[@]}"; do
        IFS=':' read -r plat_id human_name ext <<< "$platform_def"

        if [ "$DRY_RUN" = true ]; then
            log_info "[DRY-RUN] Would create: agent-gener-v$SKILL_VERSION-$plat_id$ext"
            continue
        fi

        # Copy base package to platform-specific dir
        local plat_pkg_dir="${PACKAGE_DIR}-${plat_id}"
        rm -rf "$plat_pkg_dir"
        cp -r "$PACKAGE_DIR" "$plat_pkg_dir"

        # Add platform-specific README
        generate_platform_readme "$plat_id" "$human_name" "$plat_pkg_dir/PLATFORM-README.md"

        # Add INSTALLATION-GUIDE.md (universal)
        if [ -f "$SKILL_DIR/docs/INSTALLATION-GUIDE.md" ]; then
            cp "$SKILL_DIR/docs/INSTALLATION-GUIDE.md" "$plat_pkg_dir/INSTALLATION-GUIDE.md"
        fi

        # Create archive
        cd "$(dirname "$plat_pkg_dir")"
        local archive_name="agent-gener-v${SKILL_VERSION}-${plat_id}${ext}"
        if [ "$ext" = ".tar.gz" ]; then
            tar -czf "$OUTPUT_DIR/$archive_name" "$(basename "$plat_pkg_dir")"
        else
            zip -rq "$OUTPUT_DIR/$archive_name" "$(basename "$plat_pkg_dir")"
        fi
        created_files+=("$OUTPUT_DIR/$archive_name")
        log_verbose "  ✓ $archive_name"

        # Cleanup platform dir
        rm -rf "$plat_pkg_dir"
    done

    # Also create a source-only archive (for developers)
    if [ "$DRY_RUN" = false ]; then
        local source_name="agent-gener-v${SKILL_VERSION}-source${SOURCE_EXT}"
        cd "$PACKAGE_DIR/.."
        zip -rq "$OUTPUT_DIR/$source_name" "$(basename "$PACKAGE_DIR")"
        created_files+=("$OUTPUT_DIR/$source_name")
        log_verbose "  ✓ $source_name"
    fi

    if [ "$DRY_RUN" = false ]; then
        log_success "Archives created:"
        for f in "${created_files[@]}"; do
            echo "  - $f"
        done
    fi
}

# Validate examples are properly formatted
validate_examples() {
    log_info "Validating example configurations..."

    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would validate examples/"
        return 0
    fi

    local failed=0
    for example_dir in "$SKILL_DIR/examples"/*/; do
        if [ -d "$example_dir" ]; then
            local example_name=$(basename "$example_dir")
            local config="$example_dir/configs/openclaw.json"
            if [ -f "$config" ]; then
                if python3 -m json.tool "$config" > /dev/null 2>&1; then
                    log_verbose "  ✓ $example_name: openclaw.json valid"
                else
                    log_error "  ✗ $example_name: openclaw.json invalid JSON"
                    failed=$((failed+1))
                fi
            else
                log_warning "  ⚠ $example_name: no configs/openclaw.json"
            fi
        fi
    done

    if [ $failed -gt 0 ]; then
        log_error "Example validation failed for $failed template(s)"
        exit 1
    fi
    log_success "All examples valid"
}

# Main packaging logic
main() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Agent Generator Skill Packager${NC}"
    echo -e "${BLUE}  Version: $SKILL_VERSION${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""

    # Pre-packaging checks
    run_security_check
    validate_examples

    # Create output directory
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would create output directory: $OUTPUT_DIR"
    else
        mkdir -p "$OUTPUT_DIR"
        log_info "Output directory: $OUTPUT_DIR"
    fi
    
    # Create package directory
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would create package directory: $PACKAGE_DIR"
    else
        rm -rf "$PACKAGE_DIR"
        mkdir -p "$PACKAGE_DIR"
        log_info "Creating package directory..."
    fi
    
    # Copy files (exclude development/temp files)
    log_info "Copying skill files..."
    
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would copy files from $SKILL_DIR to $PACKAGE_DIR"
        log_info "[DRY-RUN] Excluding:"
        echo "  - .git/"
        echo "  - *.log"
        echo "  - .DS_Store"
        echo "  - tmp/, temp/"
    else
        rsync -av \
            --exclude='.git/' \
            --exclude='*.log' \
            --exclude='.DS_Store' \
            --exclude='tmp/' \
            --exclude='temp/' \
            --exclude='*.tmp' \
            "$SKILL_DIR/" "$PACKAGE_DIR/"
    fi
    
    # Update version in skill.json if custom version specified
    if [ -n "$CUSTOM_VERSION" ] && [ "$DRY_RUN" = false ]; then
        log_info "Updating version to $CUSTOM_VERSION..."
        if command -v jq &> /dev/null; then
            jq ".version = \"$CUSTOM_VERSION\"" "$PACKAGE_DIR/skill.json" > tmp.json
            mv tmp.json "$PACKAGE_DIR/skill.json"
        else
            # Fallback without jq
            sed -i '' "s/\"version\": \"[^\"]*\"/\"version\": \"$CUSTOM_VERSION\"/" "$PACKAGE_DIR/skill.json"
        fi
    fi
    
    # Generate release notes
    log_info "Generating release notes..."
    
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would generate RELEASE-$SKILL_VERSION.md"
    else
        cat > "$PACKAGE_DIR/RELEASE-$SKILL_VERSION.md" << EOF
# Agent Generator Skill v$SKILL_VERSION

**Release Date**: $(date +%Y-%m-%d)

## What's New

This release includes the complete agent-gener skill for creating production-ready
multi-agent teams in OpenClaw.

## Installation

### Option 1: Install Script (Recommended)

\`\`\`bash
git clone https://github.com/openclaw/skill-agent-gener.git
cd skill-agent-gener
./install.sh
\`\`\`

### Option 2: Manual Installation

\`\`\`bash
# Copy to OpenClaw skills directory
cp -r skill-agent-gener/ ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/

# Set permissions
chmod +x ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/*.sh
\`\`\`

## Quick Start

\`\`\`bash
# Create your first agent
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/create-agent-with-feishu.sh \\
  --role customer-service \\
  --feishu-app-id YOUR_APP_ID \\
  --feishu-app-secret YOUR_APP_SECRET

# Validate
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-agent.sh --role customer-service

# Restart Gateway
openclaw gateway restart
\`\`\`

## Key Features

- ✅ Independent agent workspaces and configurations
- ✅ Dedicated Feishu app support (multi-account)
- ✅ Multi-agent collaboration with task dispatch
- ✅ Shared knowledge base with tasks.md kanban
- ✅ Industry templates for common scenarios
- ✅ Comprehensive validation and debugging tools

## Changes in v$SKILL_VERSION

- ✅ Added install.sh for easy installation
- ✅ Added update.sh for version updates
- ✅ Added skill.json metadata file
- ✅ Added LICENSE (MIT)
- ✅ Added GitHub README
- ✅ Added package-for-github.sh release script

## Documentation

- Quick Start: references/QUICKSTART.md
- Full Documentation: SKILL.md
- Troubleshooting: references/TROUBLESHOOTING.md
- Multi-Agent Guide: references/multi-agent-collaboration-best-practices.md

## Support

- GitHub Issues: https://github.com/openclaw/skill-agent-gener/issues
- Discord: https://discord.com/invite/clawd
- OpenClaw Docs: https://docs.openclaw.ai

## License

MIT License - see LICENSE file for details.
EOF
        log_success "Release notes generated: RELEASE-$SKILL_VERSION.md"
    fi
    
    # Create archive
    log_info "Creating distributable archives (per-platform)..."
    create_platform_archives
    
    # Cleanup
    if [ "$DRY_RUN" = false ]; then
        rm -rf "$PACKAGE_DIR"
    fi
    
    # Summary
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Packaging Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    
    if [ "$DRY_RUN" = true ]; then
        log_info "Dry run completed. No files were created."
    else
        log_info "Package ready for GitHub release!"
        echo ""
        echo "Next steps:"
        echo "  1. Create GitHub repository: https://github.com/new"
        echo "  2. Initialize with README (use GITHUB-README.md content)"
        echo "  3. Push code:"
        echo "     cd $PACKAGE_DIR"
        echo "     git init"
        echo "     git add ."
        echo "     git commit -m 'Initial release v$SKILL_VERSION'"
        echo "     git remote add origin https://github.com/openclaw/skill-agent-gener.git"
        echo "     git push -u origin main"
        echo "  4. Create Release on GitHub with per-platform assets:"
        echo "     - Tag: v$SKILL_VERSION"
        echo "     - Upload macOS:   agent-gener-v$SKILL_VERSION-macos.tar.gz"
        echo "     - Upload Linux:   agent-gener-v$SKILL_VERSION-linux.tar.gz"
        echo "     - Upload Windows: agent-gener-v$SKILL_VERSION-windows.zip"
        echo "     - Upload source:  agent-gener-v$SKILL_VERSION-source.zip"
        echo "     - Copy release notes from: RELEASE-$SKILL_VERSION.md"
        echo ""
    fi
}

main "$@"
