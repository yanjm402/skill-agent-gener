# Agent Generator Skill v3.6.0 - Release Notes

> **发布日期**: 2026-07-05
> **类型**: 版本归档快照（无功能变更）
> **对应版本**: `agent-gener-v3.6.0-{macos.tar.gz, linux.tar.gz, windows.zip, source.zip}`

---

## 📦 本次发布内容

v3.6.0 是 v3.5.0 的**版本归档快照**——所有交付物（脚本、文档、安装包）与 v3.5.0 完全一致，**仅版本号更新**。

### 为什么发布 v3.6.0？

家铭要求明确区分之前状态（v3.5.0 已发布 28 天）和当前状态（v3.6.0 起点），方便：
- ✅ 后续 GA / 用户能清楚知道"我用的是哪个版本"
- ✅ 回滚到 v3.5.0 时的版本对照清晰
- ✅ 团队内部版本管理和 GitHub Release 标签明确

---

## 📋 版本号变更

| 文件 | v3.5.0 | v3.6.0 |
|---|---|---|
| `skill.json` | `version: "3.5.0"` | `version: "3.6.0"` |
| `SKILL.md` frontmatter | `version: 3.5.0` | `version: 3.6.0` |
| `SKILL.md` frontmatter | `released: 2026-06-09` | `released: 2026-07-05` |
| `install.sh` | `SKILL_VERSION="3.5.0"` | `SKILL_VERSION="3.6.0"` |
| `update.sh` | (无硬编码，自动从 SKILL.md 读取) | (无变化) |
| `scripts/package-for-github.sh` | `SKILL_VERSION="3.5.0"` | `SKILL_VERSION="3.6.0"` |

---

## 💾 备份与归档

### v3.5.0 完整备份（重要）

| 类型 | 位置 | 大小 |
|---|---|---|
| **源码备份** | `~/.openclaw/workspace_dev/agent-gener-v3.5.0-backup-20260705/` | 同原目录 19 个文件 |
| **包归档** | `~/.openclaw/packages/v3.5.0-archive-20260705/` | 4 个包 ~720 KB |

### 备份验证

```bash
# 源码 diff 检查（无差异 = 完全一致）
diff -rq ~/.openclaw/workspace_dev/agent-gener/ \
         ~/.openclaw/workspace_dev/agent-gener-v3.5.0-backup-20260705/

# 包归档检查
ls -la ~/.openclaw/packages/v3.5.0-archive-20260705/
# 输出：
# agent-gener-v3.5.0-linux.tar.gz
# agent-gener-v3.5.0-macos.tar.gz
# agent-gener-v3.5.0-source.zip
# agent-gener-v3.5.0-windows.zip
```

### 回滚步骤（如需）

```bash
# 1. 恢复 v3.5.0 源码
rm -rf ~/.openclaw/workspace_dev/agent-gener/
cp -r ~/.openclaw/workspace_dev/agent-gener-v3.5.0-backup-20260705/ \
      ~/.openclaw/workspace_dev/agent-gener/

# 2. 恢复 v3.5.0 包
cp ~/.openclaw/packages/v3.5.0-archive-20260705/agent-gener-v3.5.0-* \
   ~/.openclaw/packages/
```

---

## 📦 4 个发布包

| 包 | 大小 | 平台 |
|---|---|---|
| `agent-gener-v3.6.0-macos.tar.gz` | ~161 KB | macOS 10.15+ |
| `agent-gener-v3.6.0-linux.tar.gz` | ~159 KB | Linux 全发行版 |
| `agent-gener-v3.6.0-windows.zip` | ~213 KB | Windows 10/11（需 WSL/Git Bash）|
| `agent-gener-v3.6.0-source.zip` | ~205 KB | 跨平台源码 |

> 📖 **下载指南**: [`docs/DOWNLOAD-GUIDE.md`](docs/DOWNLOAD-GUIDE.md)
> 📖 **安装指南**: [`docs/INSTALLATION-GUIDE.md`](docs/INSTALLATION-GUIDE.md)

---

## 🆕 What's New in v3.6.0

**无新增功能**。本版本专注于：

1. **版本号管理清晰化**
   - 之前状态（v3.5.0 已发布 28 天）和当前状态（v3.6.0 起点）明确分离
   - GitHub Release 标签 / 包文件名 / skill.json 统一对齐

2. **完整的备份归档机制**
   - v3.5.0 源码和包完整保留，随时可回滚
   - 双重备份（工作副本 + 包归档目录）

3. **零功能变更**
   - 用户从 v3.5.0 升级到 v3.6.0 不会有任何行为变化
   - 脚本、文档、examples 完全一致

---

## ⬆️ 从 v3.5.0 升级到 v3.6.0

由于**无功能变更**，升级操作非常简单：

```bash
# 1. 备份当前安装（v3.5.0）
cp -r ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener \
      ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener-v3.5.0-backup

# 2. 下载并安装 v3.6.0（按你的平台选对应包）
curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.6.0/agent-gener-v3.6.0-<your-os>.{tar.gz|zip}
tar -xzf agent-gener-v3.6.0-<your-os>.tar.gz
cd agent-gener-v3.6.0
./install.sh --with-security-check

# 3. 验证版本
bash ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/install.sh --version
# 输出：v3.6.0
```

---

## 🔧 技术细节

### 版本号来源（单一信任源）

`scripts/package-for-github.sh` 自动从 `SKILL.md` frontmatter 读取 `version:` 字段作为打包时的版本号。这意味着：

- 改 SKILL.md frontmatter → 自动同步到包名
- install.sh 仍硬编码 `SKILL_VERSION`（用户安装本地使用）
- 不需要手动维护多处的版本号

### 安全检查

```bash
cd ~/.openclaw/workspace_dev/agent-gener/
bash scripts/redact-secrets.sh --strict
# 输出：✅ No secrets found（v3.5.0 通过，v3.6.0 沿用）
```

### 包生成流程

```bash
cd ~/.openclaw/workspace_dev/agent-gener/
bash scripts/package-for-github.sh
# 自动生成 4 个平台包 + 每个包内嵌 PLATFORM-README.md
```

---

## 📝 GitHub Release 上传步骤

1. 创建 GitHub Release tag `v3.6.0`
2. 上传 4 个文件作为 Release assets：
   - `agent-gener-v3.6.0-macos.tar.gz`
   - `agent-gener-v3.6.0-linux.tar.gz`
   - `agent-gener-v3.6.0-windows.zip`
   - `agent-gener-v3.6.0-source.zip`
3. 把本 RELEASE-3.6.0.md 当作 Release description

---

## 📜 文档清单

| 文档 | 行数 | 内容 |
|---|---|---|
| `README.md`（NPM 位置用） | ~258 | 顶部版本 + 4 包下载指引 |
| `GITHUB-README.md`（仓库主页） | ~310 | 30 秒决策表 + 平台专属章节 |
| `SKILL.md` | ~1220 | 技能完整定义 |
| `docs/INSTALLATION-GUIDE.md` | ~372 | 多 OS 完整安装手册 |
| `docs/DOWNLOAD-GUIDE.md` | ~172 | 下载选择 + 自查系统 |
| `docs/SECURITY-RELEASE-SOP.md` | - | 发布安全 SOP |
| `CHANGELOG.md` | ~470 | 完整版本变更历史 |
| `RELEASE-3.6.0.md`（本文档） | - | v3.6.0 release notes |

---

## 🙋 维护者

- **家铭**（产品/决策）
- **Mac**（协调者，本次归档升级执行）
- **agent-gener 团队**（开发）

---

**最后更新**: 2026-07-05 09:15 (Asia/Shanghai)
