# Agent Generator Skill - 多操作系统安装指南

> **版本**: v3.6
> **适配**: agent-gener 技能 v3.5+ / v3.6+
> **覆盖平台**: macOS / Linux / Windows
> **v3.6 说明**: v3.6 是 v3.5 的版本归档快照（无功能变更）。v3.5.0 包归档位置：`~/.openclaw/packages/v3.5.0-archive-20260705/`

---

## ⚡ 30 秒选包：你应该跳到哪一节？

| 你的系统 | 跳转到 |
|---|---|
| 🍎 macOS（10.15+） | [§ macOS 安装](#-macos-安装) |
| 🐧 Linux（Ubuntu/Debian/CentOS/...） | [§ Linux 安装](#-linux-安装) |
| 🪟 Windows 10/11 | [§ Windows 安装](#-windows-安装) |
| 🛠 开发者（任何系统） | [§ 开发者安装](#-开发者安装任何平台) |

> 💡 **不确定？** 先看完整选择指南：[docs/DOWNLOAD-GUIDE.md](./DOWNLOAD-GUIDE.md)

---

## 🔍 自查：你是什么系统？

```bash
# macOS / Linux: 在 Terminal 里跑 | Windows: 在 PowerShell 里跑
uname -s                          # macOS: Darwin | Linux: Linux | Windows: not available
sw_vers        # 只 macOS
cat /etc/os-release   # 只 Linux
ver             # 只 Windows（"Microsoft Windows [Version 10.0.xxxxx]"）
```

如果你看到：
- **"Darwin"** → 你是 macOS，跳到 [macOS 安装](#-macos-安装)
- **"Linux"** 或 `Ubuntu` / `CentOS` / `Fedora` 等 → 跳到 [Linux 安装](#-linux-安装)
- **"Microsoft Windows [Version 10/11]"** → 跳到 [Windows 安装](#-windows-安装)（注意需 WSL 或 Git Bash）

---

## 📋 平台选择速查表

根据您的操作系统，下载对应版本：

| 操作系统 | 下载包 | 格式 | 完整性 |
|----------|--------|------|--------|
| **macOS** (10.15+) | `agent-gener-v3.6.0-macos.tar.gz` | tar.gz | 完整支持 |
| **Linux** (Ubuntu/Debian/CentOS/其他) | `agent-gener-v3.6.0-linux.tar.gz` | tar.gz | 完整支持 |
| **Windows 10/11** (WSL 2 推荐) | `agent-gener-v3.6.0-windows.zip` | zip | 需 WSL 或 Git Bash |
| **开发者**（任何平台） | `agent-gener-v3.6.0-source.zip` | zip | 源码包 |

> **不确定选哪个？** 按上面"操作系统"列对照下载。详细说明见 [DOWNLOAD-GUIDE.md](./DOWNLOAD-GUIDE.md)。

---

## 🍎 macOS 安装

### 系统要求
- macOS 10.15 (Catalina) 或更高
- bash 3.2+（**macOS 自带**，无需安装）
- OpenClaw 已安装
- python3（用于 JSON 验证）
- 网络连接（用于飞书 API）

### 步骤 1: 下载

```bash
# 方式 A: 浏览器下载
# 访问 https://github.com/openclaw/skill-agent-gener/releases
# 下载 agent-gener-v3.5.0-macos.tar.gz

# 方式 B: 命令行下载
curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.5.0/agent-gener-v3.5.0-macos.tar.gz
```

### 步骤 2: 解压

```bash
tar -xzf agent-gener-v3.5.0-macos.tar.gz
cd agent-gener-v3.5.0
```

### 步骤 3: 安装

```bash
# 推荐：带安全预检
./install.sh --with-security-check

# 或仅安装
./install.sh
```

### 步骤 4: 验证

```bash
# 跑诊断（应 25+/29 通过）
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh

# 跑预检
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-config.sh --all
```

### macOS 常见问题

| 问题 | 解决方案 |
|------|----------|
| "Permission denied" | `chmod +x scripts/*.sh` |
| bash 版本警告 | macOS 自带 bash 3.2 够用，可忽略 |
| 找不到 openclaw | `which openclaw` 检查 PATH |

---

## 🐧 Linux 安装

### 系统要求
- Linux 发行版（Ubuntu 20.04+ / Debian 11+ / CentOS 8+ / 其他主流）
- bash 4+ 或 5+（多数现代发行版默认）
- OpenClaw 已安装
- python3

### 步骤 1: 下载

```bash
curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.5.0/agent-gener-v3.5.0-linux.tar.gz
```

### 步骤 2: 解压

```bash
tar -xzf agent-gener-v3.5.0-linux.tar.gz
cd agent-gener-v3.5.0
```

### 步骤 3: 安装依赖（可选）

```bash
# Ubuntu / Debian
sudo apt install bash python3 jq

# CentOS / RHEL
sudo yum install bash python3 jq

# Arch
sudo pacman -S bash python3 jq
```

### 步骤 4: 安装

```bash
./install.sh --with-security-check
```

### 步骤 5: 验证

```bash
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh
```

### Linux 常见问题

| 问题 | 解决方案 |
|------|----------|
| 缺 jq | `sudo apt install jq` (Debian/Ubuntu) |
| SELinux 拦截 | `sudo chcon -t bin_t ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/*.sh` |
| systemd 限制 | 飞书 WebSocket 可能需放行 `openclaw` 二进制 |
| 路径权限 | `sudo chown -R $USER:$USER ~/.openclaw` |

---

## 🪟 Windows 安装

### ⚠️ 重要前提

agent-gener 是 **bash 脚本工具**，**Windows 原生 PowerShell 不支持**。请先选择一种 bash 环境：

| 方案 | 推荐度 | 何时选 |
|------|--------|--------|
| **WSL 2** | ⭐⭐⭐⭐⭐ | Windows 10/11 用户首选 |
| **Git Bash** | ⭐⭐⭐⭐ | 不想装 WSL 的用户 |
| **Cygwin** | ⭐⭐ | 高级用户/特殊需求 |

### 方案 A: WSL 2（推荐）

#### 启用 WSL

```powershell
# PowerShell 管理员模式
wsl --install
# 重启电脑
# 首次启动 Ubuntu 时设置用户名和密码
wsl --set-default-version 2
```

#### 在 WSL 中下载和安装

打开 WSL 终端（`wsl` 命令或 Ubuntu 图标），然后：

```bash
# 1. 下载（在 WSL 内）
curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.5.0/agent-gener-v3.5.0-windows.zip

# 2. 解压
unzip agent-gener-v3.5.0-windows.zip
cd agent-gener-v3.5.0

# 3. 安装
./install.sh --with-security-check
```

#### 验证

```bash
# 在 WSL 中
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh
```

### 方案 B: Git Bash

#### 安装 Git for Windows

1. 访问 https://gitforwindows.org/
2. 下载并安装
3. 安装选项：选 "Use Git from Git Bash only"

#### 在 Git Bash 中下载和安装

```bash
# 1. 在 Git Bash 中下载
curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.5.0/agent-gener-v3.5.0-windows.zip

# 2. 解压
unzip agent-gener-v3.5.0-windows.zip
cd agent-gener-v3.5.0

# 3. 安装
bash install.sh --with-security-check
```

### Windows 特定说明

#### 路径转换

| 上下文 | Windows 路径 | bash 路径 |
|--------|--------------|-----------|
| WSL 访问 Windows | `C:\Users\foo` | `/mnt/c/Users/foo` |
| Git Bash 访问 Windows | `C:\Users\foo` | `/c/Users/foo` |
| WSL 内部 | `/home/foo/...` | `/home/foo/...` |

#### 换行符问题

如果从 Windows 编辑脚本，可能引入 CRLF 换行符，导致脚本失败：

```bash
# 检查
file scripts/install.sh
# 输出: ... CRLF ... 则需要转换

# 修复
dos2unix scripts/*.sh
# 或
sed -i 's/\r$//' scripts/*.sh
```

#### PowerShell 调用 WSL

```powershell
# 在 PowerShell 中调用 WSL 跑 agent-gener
wsl bash -c "cd ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener && ./scripts/diagnose.sh"
```

### Windows 常见问题

| 问题 | 解决方案 |
|------|----------|
| "bash: command not found" | 装 Git Bash 或启用 WSL |
| WSL 中 openclaw 找不到 | WSL 中独立安装：`npm install -g openclaw` |
| Git Bash 跑 install.sh 报 "Permission denied" | `cd agent-gener-v3.5.0 && bash install.sh` |
| 飞书 WebSocket 在 WSL 中断连 | WSL2 网络不稳定，建议用 Git Bash |
| 脚本中文乱码 | `chcp 65001`（UTF-8） |

---

## 🛠️ 开发者安装（任何平台）

### 适用场景
- 想贡献代码
- 想自定义修改
- 想跑最新未发布版本

### 步骤

```bash
# 1. 克隆仓库
git clone https://github.com/openclaw/skill-agent-gener.git
cd skill-agent-gener

# 2. 跑安装
./install.sh --with-security-check

# 3. 验证
./scripts/diagnose.sh
./scripts/validate-config.sh --all

# 4. 跑预检
./scripts/redact-secrets.sh --strict
```

### 参与开发

```bash
# 创建分支
git checkout -b feat/my-improvement

# 修改代码
# ...

# 修改后必跑
./scripts/redact-secrets.sh --strict   # 防泄露
bash -n scripts/*.sh                    # 语法检查

# 提交
git add -A
git commit -m "feat: <description>"
git push origin feat/my-improvement

# 创建 PR
# https://github.com/openclaw/skill-agent-gener/pulls
```

---

## ✅ 安装后必做

无论哪个平台，安装后请做以下验证：

```bash
# 1. 验证 OpenClaw gateway 状态
openclaw status

# 2. 重启 gateway
openclaw gateway restart

# 3. 跑预检
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/validate-config.sh --all

# 4. 跑诊断
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh

# 5. 跑安全预检
~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/redact-secrets.sh --strict
```

---

## 🆘 仍有问题？

| 资源 | 链接 |
|------|------|
| GitHub Issues | https://github.com/openclaw/skill-agent-gener/issues |
| Discord | https://discord.com/invite/clawd |
| OpenClaw Docs | https://docs.openclaw.ai |
| 故障排查 | `references/TROUBLESHOOTING.md` |
| 安全发布 SOP | `docs/SECURITY-RELEASE-SOP.md` |

---

**最后更新**: 2026-06-09
**文档版本**: v3.5
**维护者**: agent-gener team
