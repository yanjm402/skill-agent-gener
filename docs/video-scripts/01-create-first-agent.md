# 视频脚本 #1：5 分钟创建第一个 Agent

> **时长**：5-7 分钟
> **难度**：⭐ 入门
> **目标观众**：第一次接触 OpenClaw 多 agent 系统的开发者

## 📋 视频大纲

| 时段 | 内容 | 关键画面 |
|------|------|----------|
| 0:00-0:20 | 选包 + 下载（30 秒选对版本） | 4 个包鱼骨表 + 终端 `uname` |
| 0:20-0:50 | 引入：为什么需要多 agent | 单 agent vs 多 agent 对比图 |
| 0:50-2:00 | 准备飞书应用 | 飞书开放平台操作录屏 |
| 2:00-3:30 | 创建 agent（核心） | 终端命令 + 实时输出 |
| 3:30-5:00 | 验证 + 飞书测试 | WebUI 截图 + 飞书对话录屏 |
| 5:00-6:00 | 常见坑 + 总结 + 下期预告 | 错误截图 + 修复演示 |

---

## 🎬 分镜脚本

### 🎬 第 1 镜（0:00-0:20）30 秒选对包

**画面**：GitHub Release 页面 + 包名鱼骨表

**旁白**：
> "下载 agent-gener 之前，先告诉你怎么选包。GitHub Release 页面一共有 4 个包，按你的系统选。"

**屏幕动作**：
1. 打开终端，跑 `uname -s`（Windows 用 PowerShell 跑 `ver`）
2. 弹出鱼骨表对照：

   ```
   uname 输出 → 下载包
   ─────────────────────
   "Darwin" → agent-gener-v3.5.0-macos.tar.gz
   "Linux"  → agent-gener-v3.5.0-linux.tar.gz
   Windows  → agent-gener-v3.5.0-windows.zip
   源码     → agent-gener-v3.5.0-source.zip
   ```

3. Windows 用户特别强调："下完包还需要 WSL 或 Git Bash"

4. 演示下载命令（以 macOS 为例）：
   ```bash
   curl -L -O https://github.com/openclaw/skill-agent-gener/releases/download/v3.5.0/agent-gener-v3.5.0-macos.tar.gz
   tar -xzf agent-gener-v3.5.0-macos.tar.gz
   cd agent-gener-v3.5.0
   ./install.sh --with-security-check
   ```

**旁白**：
> "下完包、解压、跑 install.sh，三步搞定安装。如果你下错包了也别删，bash 脚本跨平台能用，只是文件名带个系统名会让人看着别扭。"

**字幕/飞屏**：
- "下错了也没事" ➡️ "DOWNDLOAD-GUIDE.md 修复指南"

---

### 🎬 第 2 镜（0:20-0:50）引入

**画面**：黑底白字动画 + 单 agent 局限性图示

**旁白**：
> "你是不是已经受够了单 AI 助手？让它同时写代码、查资料、做 PPT，结果样样不行样样凑合？
> OpenClaw 多 agent 系统，让每个 agent 专注一件事。今天我们 5 分钟创建你的第一个 agent。"

**字幕**：
- 单 agent: 🤖（疲惫）
- 多 agent: 🤖💻🔍✍️（各司其职）

---

### 🎬 第 2 镜（0:50-2:00）准备飞书应用

**画面**：录屏 - 浏览器访问 `https://open.feishu.cn/app`

**旁白**：
> "首先去飞书开放平台创建一个应用。每个 agent 需要独立的飞书 app，这样能保证消息隔离和凭证安全。"

**操作**（同步高亮）：
1. 点击"创建企业应用"
2. 名称填 `My Test Agent`
3. 进入"凭证与基础信息"，复制 App ID 和 App Secret
4. 进入"权限管理"，导入权限 JSON（见下方"关键命令"）

**关键命令**（屏幕特写）：
```json
{
  "scopes": {
    "tenant": [
      "im:message",
      "im:message:send_as_bot",
      "im:chat.access_event.bot_p2p_chat:read"
    ]
  }
}
```

**旁白**：
> "权限只需要这三个。导入后记得创建版本并发布。"

---

### 🎬 第 3 镜（2:00-3:30）创建 agent（核心操作）

**画面**：终端录屏，命令行大字体

**旁白**：
> "现在打开终端，假设你创建的应用叫 'test-bot'，App ID 是 cli_xxxxx1234。"

**命令**（逐步执行，每步停顿 3 秒）：

```bash
# 1. 进入 agent-gener 技能目录
cd ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener

# 2. 运行创建脚本
bash scripts/create-agent-with-feishu.sh \
  --role test-bot \
  --feishu-app-id cli_xxxxx1234 \
  --feishu-app-secret "粘贴你的 app secret"
```

**屏幕特写 - 脚本输出**（高亮关键行）：
```
✅ 工作区已创建: /Users/.../workspace_test-bot
✅ Feishu 账号已添加
✅ Agent 已注册
✅ 绑定关系已建立
✅ 凭据已设置权限 600
```

**旁白**：
> "看到这一连串绿色对勾就成功了。脚本会自动建工作区、配飞书、注册 agent。"

---

### 🎬 第 4 镜（3:30-5:00）验证 + 飞书测试

**画面**：双屏 - 左侧终端，右侧飞书

**旁白**：
> "创建完了一定要验证，这是 v3.4 之后新增的最佳实践。"

**操作**：
```bash
# 1. 验证 agent 配置
bash scripts/validate-agent.sh --role test-bot

# 2. 重启 gateway
openclaw gateway restart

# 3. 验证绑定
openclaw agents list | grep test-bot
```

**画面切换到飞书**：
- 在飞书搜索刚创建的机器人
- 发个"hello"
- 看到机器人回复

**旁白**：
> "机器人回复了说明全链路打通。如果没回复，参考 TROUBLESHOOTING.md 的案例 1 和 3。"

---

### 🎬 第 5 镜（5:00-6:00）常见坑 + 总结 + 预告

**画面**：3 张错误截图 + 修复演示 + 下期预告

**坑 1**：App Secret 填成占位符 `cli_xxxxx…`
- **现象**：发消息失败 `code 10014`
- **修复**：用真实 secret 重新跑创建脚本

**坑 2**：忘重启 gateway
- **现象**：WebUI 看不到新 agent
- **修复**：`openclaw gateway restart`

**坑 3**：飞书应用没发布
- **现象**：机器人发不出消息
- **修复**：飞书开放平台 → 版本管理 → 发布

**下期预告**

**画面**：文字动画

**旁白**：
> "下期我们用 10 分钟搭建 4 人自媒体团队：从模板一键部署，到 24 步工作流落地。点赞关注不迷路。"

---

## 📦 后期制作清单

- [ ] 录制终端操作（建议分辨率 1920x1080，字号 18pt+）
- [ ] 录制飞书后台操作（注意脱敏 App Secret）
- [ ] 准备 3 张错误截图（找实际生产问题截图）
- [ ] 配音（建议男声，语速 200 字/分钟）
- [ ] 背景音乐（轻快电子乐，B 站/抖音可商用版权）
- [ ] 字幕（关键术语高亮）
- [ ] 封面图（标题 + 关键画面截图）

---

## 🎯 关键成功指标

- 观众能在不看文档的情况下，跟随视频在 7 分钟内创建成功
- 评论区 80% 反馈"一次成功"（如失败，多半是 secret 问题）
