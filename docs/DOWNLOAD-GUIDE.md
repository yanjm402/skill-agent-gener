# Agent Generator Skill - 下载选择指南

> **老大必看提示**：本文档帮你用 **30 秒** 选对你的操作系统该下载哪个包。

---

## ⚡ 30 秒决策表

| 你的操作系统 | 你应该下载 | 大小 |
|---|---|---|
| 🍎 **macOS**（10.15+，包括 M1/M2/M3） | `agent-gener-v3.6.0-macos.tar.gz` | ~161 KB |
| 🐧 **Linux**（Ubuntu/Debian/CentOS/Arch/...） | `agent-gener-v3.6.0-linux.tar.gz` | ~159 KB |
| 🪟 **Windows**（10/11，WSL 或 Git Bash） | `agent-gener-v3.6.0-windows.zip` | ~213 KB |
| 🛠 **想看/改源码**（任何系统） | `agent-gener-v3.6.0-source.zip` | ~205 KB |

> 💡 **总有一个适合你。** 看不清用哪个？下面"自助判断"段帮你。

---

## 🤔 我不确定自己是什么系统？自查清单

### macOS 用户

```bash
# 看左上角 🍎 图标 → 「关于本机」
# 或在终端跑：
uname -s    # 输出 Darwin
sw_vers     # 输出 ProductName: macOS + 版本号
```

如果输出 `Darwin` → ✅ 你用 macOS 包。

### Linux 用户

```bash
cat /etc/os-release    # 看 NAME=Ubuntu / NAME=CentOS 等
uname -s               # 输出 Linux
```

如果输出 `Linux` → ✅ 你用 Linux 包。

### Windows 用户

```powershell
# PowerShell 跑：
ver
# 输出 Microsoft Windows [Version 10.0.xxxxx]
```

如果输出 `Windows 10/11` → ✅ 你用 Windows 包。
⚠️ **注意**：Windows 用户还要先装 WSL 或 Git Bash（详见 PLATFORM-README.md）。

### 不确定 / 别的系统（BSD、ChromeOS 等）

下 `source.zip` 包，跨平台通用。

---

## 📦 4 个包到底有什么差异？

虽然包名不同，但**功能完全一致**。差异只在压缩格式与路径说明：

| 内容 | macOS 包 | Linux 包 | Windows 包 | Source 包 |
|---|---|---|---|---|
| 压缩格式 | `.tar.gz` | `.tar.gz` | `.zip` | `.zip` |
| 跨平台兼容 | ✅ macOS | ✅ Linux | ✅ Windows (WSL/Git Bash) | ✅ 全平台 |
| 内置 PLATFORM-README | macOS 版 | Linux 版 | Windows 版 | 通用 |
| 内置 INSTALLATION-GUIDE.md | ✅ | ✅ | ✅ | ✅ |
| 内置 SKILL.md + scripts/ + references/ | ✅ | ✅ | ✅ | ✅ |
| **install.sh** | ✅ | ✅ | ✅ | ✅ |
| **update.sh** | ✅ | ✅ | ✅ | ✅ |

> 🔍 **结论**：4 个包**内容实质相同**，差异只是"压缩格式 + 平台专属说明"。脚本（bash）是跨平台的，**随便哪个包在任何系统上都能跑**——只是用对包文件名更直观。

---

## 🚫 下错了怎么办？

### 我是 macOS，下到了 Linux 包
- ✅ **能正常用**：脚本是跨平台兼容的
- ⚠️ 文件名含 `linux` 有点困惑：建议删了重下 macOS 包
- 改名：手动改 `agent-gener-v3.6.0-linux.tar.gz` 为 `agent-gener-v3.6.0-macos.tar.gz` 也行

### 我是 Windows，下到了 Linux 包
- ✅ **能在 WSL/Git Bash 里正常用**
- ⚠️ 没有 Windows 路径说明：参考 `docs/INSTALLATION-GUIDE.md` 的 Windows 章节

### 我下到了 source 包
- ✅ **完全能用**，和选 macOS/Linux/Windows 包本质相同
- 📦 只是多了 `zip` 格式，方便 Windows 用户（无需 tar）

### 我是 Linux，下到了 macOS 包
- ✅ **正常用**：macOS bash 脚本本身兼容 Linux（脚本只用了基础 POSIX）
- 建议改名重下更清晰

---

## 🚀 选好包后，下一步是什么？

下载包之后，进入该平台的"详细使用指南"：

- **macOS 包内**：`PLATFORM-README.md` 第一行是 "macOS 安装指南"
- **Linux 包内**：`PLATFORM-README.md` 第一行是 "Linux 安装指南"
- **Windows 包内**：`PLATFORM-README.md` 第一行是 "Windows 安装指南"

或者直接看下面这个总入口：

```bash
# 任何包解压后都有 INSTALLATION-GUIDE.md
cat INSTALLATION-GUIDE.md
```

---

## ❓ 常见问题

### Q1: 我用 Linux 的哪个发行版版本能用？
A: **主流 Linux 都能用**：
- Ubuntu 20.04+
- Debian 11+
- CentOS / RHEL 8+
- Fedora 35+
- Arch / Manjaro（最新）
- 其他基于上述的发行版

### Q2: 我用 Linux 服务器无 GUI，可以吗？
A: **可以**。技能是纯 bash，无 GUI 依赖。飞书 WebSocket 也支持后台运行。

### Q3: Windows 用户为什么必须用 WSL/Git Bash？
A: 因为 agent-gener 的所有脚本都是 bash 写的。移植到 PowerShell 会损失大量功能（如 `set -e`、`BASH_VERSINFO` 等）。

### Q4: 我可以下 2 个包对比吗？
A: 可以，但没必要。包内 SKILL.md 一样的，差异只在 PLATFORM-README。

### Q5: 不用包，直接 git clone 行吗？
A: **可以**，对开发者来说反而更方便（以后好更新）：
```bash
git clone https://github.com/openclaw/skill-agent-gener.git
cd skill-agent-gener
./install.sh --with-security-check
```

### Q6: 我是企业内网，无法访问 GitHub，怎么办？
A: 用 `agent-gener-v3.6.0-source.zip` 离线安装。包内有完整安装说明。
（4 个包任何一个都能离线安装，无需联网。）

---

## 📊 包大小对比

| 包 | 大小 | 解压后 |
|---|---|---|
| `agent-gener-v3.6.0-macos.tar.gz` | ~161 KB | ~720 KB |
| `agent-gener-v3.6.0-linux.tar.gz` | ~159 KB | ~720 KB |
| `agent-gener-v3.6.0-windows.zip` | ~213 KB | ~720 KB |
| `agent-gener-v3.6.0-source.zip` | ~205 KB | ~720 KB |

> 💡 解压后体积都差不多（因为脚本内容相同）。Windows 包略大是因为多了 PLATFORM-README.md 的多语言说明。

---

## 🆘 选对了包但装不上？

- 跑诊断：`./scripts/diagnose.sh`
- 看故障排查：`references/TROUBLESHOOTING.md`
- 提 issue：[GitHub Issues](https://github.com/openclaw/skill-agent-gener/issues)

---

**最后更新**：2026-07-04  
**文档版本**：v3.5 配套  
**维护者**：agent-gener 团队 / Mac 协调者
