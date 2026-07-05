# 视频脚本 #2：配置多 Agent 协作

> **时长**：8-10 分钟
> **难度**：⭐⭐ 进阶
> **前置知识**：已看完 #1
> **目标观众**：想用 OpenClaw 搭团队协作的开发者

## 📋 大纲

| 时段 | 内容 | 关键画面 |
|------|------|----------|
| 0:00-0:30 | 引入：单 agent 的局限 | 多个失败案例 |
| 0:30-2:00 | 4 人团队设计 | 角色矩阵图 |
| 2:00-4:00 | 群组路由配置 | openclaw.json 配置 + 飞书建群录屏 |
| 4:00-6:30 | agentToAgent 通信 | manager → researcher 任务派发 |
| 6:30-8:00 | 提及门控 + 立即响应 | 群聊录屏 |
| 8:00-9:00 | 验证 + 排错 | 终端 + 飞书双屏 |
| 9:00-10:00 | 总结 + 下期 | 流程图动画 |

---

## 🎬 分镜脚本

### 🎬 第 1 镜（0:00-0:30）引入

**画面**：动画 - 单 agent 同时干 4 件事，最后崩溃

**旁白**：
> "上期我们建好了单 agent，但现实任务是：调研 + 写作 + 排版 + 设计，全让一个 AI 干，结果样样不行。
> 今天我们搭建 4 人团队，让 manager 派活、researcher 调研、editor 写作、designer 出图。"

---

### 🎬 第 2 镜（0:30-2:00）4 人团队设计

**画面**：4 人团队架构图 + 角色职责表

**团队角色表**（屏幕特写）：

| 角色 | 职责 | 模型 |
|------|------|------|
| manager | 任务拆解、派发、汇报 | qwen3.5-plus |
| researcher | 行业调研、素材收集 | qwen3-max |
| editor | 文章撰写、风格统一 | qwen3-max |
| designer | 封面图、内文配图 | qwen3.5-plus |

**关键概念 - 飞书群设计**：
- **主工作群**：老板 + manager（manager 一对一服务老板）
- **协作群**：老板 + 4 个 agent（提及门控，谁 @ 谁响应）

**旁白**：
> "群组设计是关键：主群只 manager 响应（避免老板私聊误触发全员），协作群全员可响应但需 @ 触发。"

---

### 🎬 第 3 镜（2:00-4:00）群组路由配置

**画面**：终端 + JSON 编辑器分屏

**操作 1 - 创建 2 个飞书群**：
1. 飞书客户端 → 创建群"主工作群"（只加 manager 机器人 + 老板）
2. 飞书客户端 → 创建群"协作群"（加 4 个 agent + 老板）
3. 复制两个群的 chat_id（用浏览器抓包或调试模式查看）

**操作 2 - 编辑 openclaw.json**：

```json
{
  "bindings": [
    {
      "agentId": "manager",
      "match": {
        "channel": "feishu",
        "accountId": "manager-feishu-account",
        "peer": {"kind": "group", "id": "oc_主群ID"}
      }
    },
    {
      "agentId": "manager",
      "match": {
        "channel": "feishu",
        "accountId": "manager-feishu-account",
        "peer": {"kind": "group", "id": "oc_协作群ID"}
      }
    },
    {
      "agentId": "researcher",
      "match": {
        "channel": "feishu",
        "accountId": "researcher-feishu-account",
        "peer": {"kind": "group", "id": "oc_协作群ID"}
      }
    }
    // ... editor / designer 类似
  ],
  "channels": {
    "feishu": {
      "groups": {
        "oc_主群ID": {"requireMention": false},
        "oc_协作群ID": {"requireMention": true}
      }
    }
  }
}
```

**旁白**：
> "注意 requireMention：主群 false（manager 主动响应老板），协作群 true（必须 @ 才响应，避免一呼百应）。"

---

### 🎬 第 4 镜（4:00-6:30）agentToAgent 通信

**画面**：manager 终端 + researcher 终端 + 飞书三屏

**关键配置**：
```json
{
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "manager", "researcher", "editor", "designer"]
    },
    "sessions": {"visibility": "all"}
  }
}
```

**演示流程**（实时录屏）：
1. 老板在主工作群发："调研一下小红书最新爆款笔记"
2. manager 收到 → 自动拆任务 → `sessions_send` 给 researcher
3. researcher 收到 → 调研 → 回复 manager → 同步到协作群

**关键代码 - manager 派发逻辑**（特写）：
```python
# manager 内部逻辑（伪代码）
if "调研" in task:
    sessions_send(
        sessionKey="agent:researcher:main",
        message=f"请调研: {task}\n交付: {output_path}\n时限: 30min"
    )
    # 同步到协作群
    feishu_send_group("manager", "team", "已派发调研给 researcher")
```

**旁白**：
> "agent 间通信靠 sessions_send，绑定群同步靠 feishu_send_group.py。这两个工具是 4 人团队的灵魂。"

---

### 🎬 第 5 镜（6:30-8:00）提及门控 + 立即响应

**画面**：协作群录屏 - 4 个 agent 同时在线

**演示 1 - 无 @ 触发**：
- 老板发"今天天气不错"
- 4 个 agent **都不响应** ✅

**演示 2 - @ researcher**：
- 老板发"@researcher 帮我查下 XX"
- 只有 researcher 响应 ✅

**演示 3 - 跨 agent 派发**：
- manager 自动 @editor
- editor 收到任务并开始执行

**旁白**：
> "这就是 requireMention 的威力：避免群被刷屏，又能让指定 agent 精准响应。"

---

### 🎬 第 6 镜（8:00-9:00）验证

**操作**：
```bash
# 1. 跑 v3.5 新增的 --all 验证
bash scripts/validate-config.sh --all

# 2. 跑诊断
bash scripts/diagnose.sh
```

**预期输出**：
- 22 项检查通过
- 凭证预检通过
- 飞书 API 可达

---

### 🎬 第 7 镜（9:00-10:00）总结

**画面**：流程图动画

**核心 4 件套**：
1. **2 个飞书群**（主群 + 协作群）
2. **bindings 群组路由**（每个 agent 绑自己的群）
3. **agentToAgent 通信**（sessions_send 派发）
4. **requireMention 门控**（避免一呼百应）

**下期预告**：差异化模型配置（每 agent 用最适合的模型）

---

## 📦 后期清单

- [ ] 录屏：飞书建群（注意群名脱敏）
- [ ] 录屏：openclaw.json 编辑（用 vscode 突出 JSON 语法高亮）
- [ ] 三屏素材：manager / researcher / editor 同框
- [ ] 配音：建议 220 字/分钟
- [ ] 动画：4 人团队架构图
