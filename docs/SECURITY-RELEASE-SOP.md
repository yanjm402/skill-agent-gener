# 发布安全 SOP（v3.5+ 新增 · v3.6 沿用）

> **目的**：确保 agent-gener 技能发布到 GitHub 前**无任何敏感信息泄露**。

## 🛡️ 核心原则

1. **agent-gener 技能目录** → 严格脱敏（要发 GitHub）
2. **工作区 MEMORY.md 等** → 保留真实凭证（要保证团队运行）
3. **绝不** 把工作区目录 commit 到 agent-gener 仓库

---

## 📋 发布前必跑清单

### 步骤 0：多 OS 打包（v3.5+）

```bash
cd ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener
bash scripts/package-for-github.sh
```

**自动生成 4 个平台包**到 `$HOME/.openclaw/packages/`：

| 输出文件 | 平台 | 格式 |
|----------|------|------|
| `agent-gener-v3.5.0-macos.tar.gz` | macOS (10.15+) | tar.gz |
| `agent-gener-v3.5.0-linux.tar.gz` | Linux | tar.gz |
| `agent-gener-v3.5.0-windows.zip` | Windows (WSL/Git Bash) | zip |
| `agent-gener-v3.5.0-source.zip` | 开发者源码 | zip |

每个平台包内嵌**专属 `PLATFORM-README.md`**（macOS / Linux / Windows 各自安装步骤）。

打包流程自动包含：
- ✅ 安全预检（`redact-secrets.sh --strict`）
- ✅ examples 配置验证
- ✅ 平台专属 README 生成

### 步骤 1：跑预检脚本
```bash
cd ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener
bash scripts/redact-secrets.sh --strict
```

**预期输出**：
```
✅ 全部通过，可以安全发布到 GitHub！
```

### 步骤 2：检查 .gitignore
```bash
cat .gitignore
```

**应包含**：
- `*.local.json`
- `credentials/`
- `auth-profiles.json`
- `/Users/`、`/home/`
- `*.bak`

### 步骤 3：手动抽查 5 个关键文件
```bash
# 这些文件最可能含真实凭证
grep -E "cli_[a-z0-9]{16}|oc_[a-f0-9]{32}|ou_[a-f0-9]{32}" \
  SKILL.md \
  references/multi-agent-feishu.md \
  references/multi-agent-collaboration-best-practices.md \
  references/feishu-setup.md \
  references/user-notification-guide.md
```

**预期输出**：仅显示占位符 `cli_xxxx_*`、`oc_xxxx_*`、`ou_your_*`

### 步骤 4：检查 Git 状态
```bash
# 假设已 git init
git status
git diff --stat

# 确认无以下文件
# - auth-profiles.json
# - openclaw.json (用户配置)
# - credentials/ 目录
# - 任何 .local.* 文件
```

### 步骤 5：打 tag 前最终确认
```bash
# 检查即将提交的所有文件
git ls-files | xargs grep -lE "cli_[a-z0-9]{16}|oc_[a-f0-9]{32}" 2>/dev/null
# 预期：无输出
```

---

## 🚨 紧急情况：如果发现真实凭证已 push

### 立即响应
```bash
# 1. 立即 rotate（轮换）所有相关凭证
# 飞书 app: 飞书开放平台 → 重置 App Secret
# API key: 服务商控制台 → 重新生成

# 2. 从 Git 历史中删除
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch <file-with-secret>" \
  --prune-empty -- --all

# 3. 强制推送
git push origin --force --all

# 4. 通知 GitHub 支持
# https://support.github.com/contact
```

---

## 📊 预检覆盖的敏感类型

| 类型 | 模式 | 严重度 |
|------|------|--------|
| 飞书 appId | `cli_[a-z0-9]{16,}` | 🔴 critical |
| 飞书 chat_id | `oc_[a-f0-9]{32}` | 🔴 critical |
| 飞书 open_id | `ou_[a-f0-9]{32}` | 🔴 critical |
| 飞书 appSecret | `"appSecret": "<20+字符>"` | 🔴 critical |
| OpenAI key | `sk-[A-Za-z0-9]{20,}` | 🔴 critical |
| GitHub token | `ghp_[A-Za-z0-9]{20,}` | 🔴 critical |
| AWS key | `AKIA[A-Z0-9]{16,}` | 🔴 critical |
| Slack token | `xox[baprs]-...` | 🔴 critical |
| 真实用户名 | `your-name` 等占位符 | 🟡 warning |
| 真实路径 | `/Users/<真实名>/` | 🟡 warning |
| 真实 IP | `x.x.x.x` | 🟡 warning |
| 真实邮箱 | `<user>@<domain>` | 🟡 warning |

---

## 🔄 持续维护

### 每次新增文件
1. **先** 用占位符（`cli_xxxx_<role>` / `<your-app-secret>`）
2. **再** 跑 `redact-secrets.sh` 验证
3. **最后** commit

### 每次更新 PR
```bash
# PR 提交前必跑
bash scripts/redact-secrets.sh --strict && \
  git add -A && \
  git commit -m "feat: <description>" && \
  git push
```

### 每月
- 跑一次 `redact-secrets.sh --strict`
- 审查 agent-gener 目录结构
- 复盘"是否又有新类型的敏感信息漏检"

---

## 🆘 联系支持

发现问题但不知如何脱敏时：
- 提 issue 标注 `security` 
- 或联系 agent-gener 维护者

---

**最后更新**: 2026-06-09  
**文档版本**: v1.0  
**维护者**: Mac 协调者
