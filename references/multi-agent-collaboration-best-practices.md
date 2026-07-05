# 多 Agent 协作最佳实践

**基于生产环境实战经验总结**  
**更新时间**: 2026-04-08  
**版本**: v1.0

---

## 📋 目录

1. [群组路由方案对比](#群组路由方案对比)
2. [推荐配置：混合模式](#推荐配置混合模式)
3. [Agent 间任务派发机制](#agent 间任务派发机制)
4. [完整配置示例](#完整配置示例)
5. [HEARTBEAT.md 模板](#heartbeatmd 模板)
6. [TOOLS.md 模板](#toolsmd 模板)

---

## 群组路由方案对比

### 方案 A：群组路由 + 提及门控 ⭐⭐⭐⭐⭐

**配置方式：**
- 2 个飞书群：主工作群 + 协作群
- 精确的群组路由绑定
- 提及门控避免抢答

**优点：**
- ✅ 职责清晰，主群/协作群分离
- ✅ 提及门控避免多 agent 抢答
- ✅ 配置简单，易于理解
- ✅ 飞书原生支持，稳定可靠

**缺点：**
- ❌ 需要 2 个群管理

**适用场景：** 生产环境、职责明确的团队

---

### 方案 B：广播群组模式 ⭐⭐

**配置方式：**
- 使用 `broadcast` 配置
- 一条消息触发多个 agent 同时响应

**优点：**
- ✅ 多视角同时响应
- ✅ 适合复杂问题讨论

**缺点：**
- ❌ 目前仅支持 WhatsApp
- ❌ agent 之间看不到彼此回复
- ❌ 可能消息刷屏

**适用场景：** 飞书暂不支持

---

### 方案 C：单群 + Agent 间通信 ⭐⭐⭐

**配置方式：**
- 只维护 1 个群
- 通过 `sessions_send` 实现 agent 间通信

**优点：**
- ✅ 只需 1 个群
- ✅ 回复统一，不刷屏
- ✅ 类似真实团队流程

**缺点：**
- ❌ manager 需要主动协调
- ❌ 增加 manager 负担
- ❌ 响应速度较慢

**适用场景：** 希望统一回复入口

---

### 方案 D：混合模式（推荐）⭐⭐⭐⭐⭐

**配置方式：**
- 方案 A + 方案 C 结合
- 2 个群 + agent 间通信

**优点：**
- ✅ 灵活性强
- ✅ 正式任务走主群
- ✅ 快速协作走协作群
- ✅ 支持 agent 间自动转发

**缺点：**
- ❌ 配置稍复杂

**适用场景：** 需要灵活性的生产环境

---

## 推荐配置：混合模式

### 群组规划

| 群组 | 飞书群 ID | 成员 | 用途 |
|------|---------|------|------|
| **主工作群** | `oc_xxx` | manager + 老板 | 正式任务下达入口 |
| **协作群** | `oc_yyy` | 4 个 agent + 老板 | 内部协作、快速沟通 |

### 配置要点

1. **主工作群**：只绑定 manager，老板直接下达任务
2. **协作群**：绑定所有 agent，启用提及门控
3. **agent 间通信**：启用 `sessions_send`，manager 自动派发任务

---

## Agent 间任务派发机制

### 工作流程

```
老板 → @manager 下达任务
     │
     ├→ manager 识别任务类型（关键词）
     │
     ├→ 使用 sessions_send 派发给对应 agent
     │   ├→ researcher（调研类）
     │   ├→ editor（写作类）
     │   └→ coder（技术类）
     │
     ├→ agent 执行并回复
     │
     └→ manager 汇总结果 → 回复老板
```

### 任务识别关键词

**调研员任务关键词：**
- 调研、研究、分析、调查
- 市场、竞品、行业、趋势
- 搜集、整理、汇总

**写作员任务关键词：**
- 写作、撰写、编辑、校对
- 文章、博客、文案、脚本
- 内容、创作、润色

**技术员任务关键词：**
- 代码、脚本、程序、开发
- 数据、处理、自动化、工具
- 技术、实现、部署

### sessions_send 使用示例

**manager 派发给 researcher：**
```
sessions_send(
  sessionKey="researcher:main",
  message="【新任务派发】\n任务：调研 AI 行业趋势\n截止时间：2026-04-09\n优先级：中"
)
```

**agent 回复 manager：**
```
sessions_send(
  sessionKey="manager:main",
  message="【任务完成】✅\n产出：shared/notes/research/ai-trends.md"
)
```

---

## 完整配置示例

### openclaw.json - Bindings 配置

```json
{
  "bindings": [
    {
      "type": "route",
      "agentId": "manager",
      "match": {
        "channel": "feishu",
        "accountId": "manager-feishu-account",
        "peer": {
          "kind": "group",
          "id": "oc_xxxx_leader_group"
        }
      }
    },
    {
      "type": "route",
      "agentId": "manager",
      "match": {
        "channel": "feishu",
        "accountId": "manager-feishu-account",
        "peer": {
          "kind": "group",
          "id": "oc_xxxx_team_group"
        }
      }
    },
    {
      "type": "route",
      "agentId": "researcher",
      "match": {
        "channel": "feishu",
        "accountId": "researcher-feishu-account",
        "peer": {
          "kind": "group",
          "id": "oc_xxxx_team_group"
        }
      }
    },
    {
      "type": "route",
      "agentId": "editor",
      "match": {
        "channel": "feishu",
        "accountId": "editor-feishu-account",
        "peer": {
          "kind": "group",
          "id": "oc_xxxx_team_group"
        }
      }
    },
    {
      "type": "route",
      "agentId": "coder",
      "match": {
        "channel": "feishu",
        "accountId": "coder-feishu-account",
        "peer": {
          "kind": "group",
          "id": "oc_xxxx_team_group"
        }
      }
    }
  ],
  "channels": {
    "feishu": {
      "groups": {
        "oc_xxxx_team_group": {
          "requireMention": true
        }
      }
    }
  },
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "manager", "researcher", "editor", "coder"]
    },
    "sessions": {
      "visibility": "all"
    }
  }
}
```

---

## HEARTBEAT.md 模板

### manager/HEARTBEAT.md

```markdown
# HEARTBEAT.md - 项目经理自动任务

## 🔄 自动任务检查（每次 heartbeat 执行）

### 1. 检查共享任务看板
- 读取 `~/.openclaw/shared/tasks.md`
- 识别状态变化的任务
- 通知相关 agent

### 2. 任务自动派发规则

**当收到新任务请求时：**

```
任务类型识别 → 自动派发给对应 agent → 更新任务看板 → 通知执行者
```

**派发逻辑：**
- 📊 调研/分析类 → `@researcher`
- ✍️ 写作/编辑类 → `@editor`
- 💻 代码/技术类 → `@coder`
- 📋 协调/管理类 → `manager` 自己处理

### 3. Agent 间通信协议

**使用 `sessions_send` 转发任务：**

```
目标 agent: researcher/editor/coder
消息格式：
【新任务派发】
任务 ID: <自动生成>
任务描述：<具体内容>
截止时间：<可选>
依赖任务：<可选>
优先级：高/中/低
```

### 4. 任务完成确认流程

**当 agent 完成任务时：**
1. agent 回复完成消息
2. manager 更新 `tasks.md` 状态
3. 通知任务请求方（如有）

---

## 📝 待办事项

- [ ] 检查是否有新任务需要派发
- [ ] 跟踪进行中的任务进度
- [ ] 更新任务看板
- [ ] 协调跨 agent 协作

---

**最后更新**: 2026-04-08
```

---

### researcher/HEARTBEAT.md

```markdown
# HEARTBEAT.md - 调研员自动任务

## 🔄 任务接收与处理

### 监听来自 manager 的任务派发

**任务来源：** `sessions_send` from `manager`

**识别格式：**
```
【新任务派发】
任务：<任务描述>
```

### 任务处理流程

1. **接收任务** → 确认收到
2. **执行任务** → 按要求的产出位置保存
3. **完成任务** → 回复 manager + 更新任务看板

### 标准回复格式

**任务确认：**
```
【任务已接收】
任务 ID: <引用原任务 ID>
开始时间：YYYY-MM-DD HH:mm
预计完成：YYYY-MM-DD
```

**任务完成：**
```
【任务完成】✅
任务 ID: <引用原任务 ID>
完成时间：YYYY-MM-DD HH:mm
产出：shared/notes/<category>/<filename>.md
```

---

## 📁 产出规范

**调研报告统一保存到：**
`~/.openclaw/shared/notes/research/`

**文件命名：**
`YYYYMMDD-<主题关键词>.md`

**报告模板：**
```markdown
# <报告标题>

## 调研背景
<为什么做这个调研>

## 核心发现
- 发现 1
- 发现 2

## 详细分析
<分章节详细分析>

## 结论与建议
<总结 + 可执行建议>

---
调研员：researcher
完成时间：YYYY-MM-DD
```

---

**最后更新**: 2026-04-08
```

---

## TOOLS.md 模板

### manager/TOOLS.md

```markdown
# TOOLS.md - 项目经理本地配置

## 🤖 Agent 间通信配置

### 可用 Agent 列表

| Agent ID | 角色 | 职责 |
|----------|------|------|
| `researcher` | 调研员 | 信息搜集、市场调研、竞品分析 |
| `editor` | 写作员 | 内容创作、文案撰写、编辑校对 |
| `coder` | 技术员 | 脚本开发、数据处理、自动化 |
| `main` | 主 agent | 备用支持 |

### 使用 `sessions_send` 转发任务

**基本语法：**
```
sessions_send(sessionKey="<agentId>:<sessionType>", message="<任务内容>")
```

**示例 - 派发给调研员：**
```
sessions_send(
  sessionKey="researcher:main",
  message="【新任务派发】\n任务：调研 AI Agent 行业趋势\n截止时间：2026-04-09\n优先级：中\n要求：输出调研报告到 shared/notes/research/"
)
```

**示例 - 派发给写作员：**
```
sessions_send(
  sessionKey="editor:main",
  message="【新任务派发】\n任务：撰写技术博客《OpenClaw 多 agent 协作》\n截止时间：2026-04-10\n依赖：researcher 的调研报告\n优先级：高"
)
```

**示例 - 派发给技术员：**
```
sessions_send(
  sessionKey="coder:main",
  message="【新任务派发】\n任务：编写数据爬取脚本\n技术要求：Python + requests\n输出：shared/notes/code/\n优先级：中"
)
```

---

## 📋 任务派发模板

### 标准任务消息格式

```markdown
【新任务派发】
━━━━━━━━━━━━━━━━
任务 ID: TASK-YYYYMMDD-XXX
派发时间：2026-04-08 14:00
派发人：manager

📌 任务描述
<具体任务内容>

📅 截止时间
<YYYY-MM-DD>

🔗 依赖任务
<可选，如：TASK-YYYYMMDD-XXX 的产出>

⚡ 优先级
高 / 中 / 低

📁 产出位置
shared/notes/<category>/

📝 备注
<其他要求或说明>
━━━━━━━━━━━━━━━━
请在任务完成后回复【任务完成】+ 产出链接
```

---

## 🔄 自动任务识别关键词

**调研员任务关键词：**
- 调研、研究、分析、调查
- 市场、竞品、行业、趋势
- 搜集、整理、汇总

**写作员任务关键词：**
- 写作、撰写、编辑、校对
- 文章、博客、文案、脚本
- 内容、创作、润色

**技术员任务关键词：**
- 代码、脚本、程序、开发
- 数据、处理、自动化、工具
- 技术、实现、部署

---

## 📊 任务状态管理

**任务状态流转：**
```
待开始 → 进行中 → 已完成
              ↓
            已阻塞（需要协调）
```

**更新任务看板位置：**
`~/.openclaw/shared/tasks.md`

**更新格式：**
- 待开始：`- [ ] 任务描述 — 派发人：manager`
- 进行中：`- [➡] 任务描述 — 执行者：<agent> — 派发人：manager`
- 已完成：`- [✅] 任务描述 — 完成时间：YYYY-MM-DD — 产出：路径`

---

## 🎯 协作流程示例

### 场景：内容创作项目

```
1. 用户向 manager 下达需求：
   "我们需要一篇关于 AI 趋势的文章"

2. manager 分解任务：
   → 派发给 researcher：调研 AI 趋势
   → 等待调研报告完成
   → 派发给 editor：撰写文章
   → 等待文章完成
   → 回复用户

3. 任务看板自动更新
```

### 场景：技术开发项目

```
1. 用户向 manager 下达需求：
   "帮我写个脚本处理 Excel 数据"

2. manager 派发：
   → 派发给 coder：开发脚本
   → 如有需要，派发给 researcher：调研类似方案
   → 等待完成
   → 回复用户
```

---

## ⚠️ 注意事项

1. **任务派发前**先确认 agent 当前负载
2. **紧急任务**使用高优先级标记
3. **依赖任务**明确标注前置条件
4. **产出位置**统一使用 shared/ 目录
5. **任务完成**后及时更新看板

---

**配置版本**: v1.0  
**最后更新**: 2026-04-08
```

---

## 共享知识库结构

```
~/.openclaw/shared/
├── board.md              # 团队公告栏
├── tasks.md              # 任务看板
├── AUTOMATION-WORKFLOW.md  # 完整工作流程文档
├── notes/
│   ├── research/         # 调研报告
│   ├── drafts/           # 文章草稿
│   └── code/             # 代码脚本
└── scripts/
    └── dispatch-task.md  # 任务派发说明
```

---

## 任务看板示例

```markdown
# 任务看板

## ➡ 进行中

- [2026-04-08] 编辑：《OpenClaw 实战指南》撰写 — 派发人：manager
  - 预计完成：2026-04-10
  - 依赖：调研员的调研报告

## ✅ 已完成

- [2026-04-08] 调研员：AI Agent 技术调研 — 派发人：manager
  - 完成时间：2026-04-08 18:30
  - 产出：shared/notes/research/ai-trends.md

## ⏳ 待开始

- [2026-04-08] 调研员：市场调研报告 — 派发人：manager
  - 预计完成：2026-04-10
- [2026-04-08] 技术员：数据可视化脚本 — 派发人：manager
```

---

## 快速开始检查清单

### 配置完成后

- [ ] 在飞书创建 2 个群（主工作群 + 协作群）
- [ ] 拉入对应 agent 机器人
- [ ] 更新 `openclaw.json` 的 bindings 配置
- [ ] 启用提及门控（`requireMention: true`）
- [ ] 重启 Gateway（`openclaw gateway restart`）
- [ ] 测试消息路由
- [ ] 测试任务派发

### 测试流程

1. **主工作群测试**：
   - 发送消息 → 只有 manager 响应 ✅

2. **协作群测试**：
   - 不 @ 任何人 → 无人响应 ✅
   - @researcher → 只有 researcher 响应 ✅

3. **任务派发测试**：
   - @manager "调研 AI 趋势"
   - 检查 manager 是否使用 sessions_send 转发 ✅
   - 检查 researcher 是否收到任务 ✅
   - 检查任务看板是否更新 ✅

---

## 常见问题

### Q: 多个 agent 同时响应怎么办？

**A:** 启用提及门控，在协作群配置：
```json
{
  "channels": {
    "feishu": {
      "groups": {
        "oc_xxx": {
          "requireMention": true
        }
      }
    }
  }
}
```

### Q: manager 如何识别任务类型？

**A:** 在 manager 的 `TOOLS.md` 中配置关键词识别规则，自动匹配对应 agent。

### Q: 任务完成如何通知？

**A:** agent 使用 `sessions_send` 回复 manager，manager 更新任务看板并通知请求方。

### Q: 如何处理依赖任务？

**A:** 在任务消息中标注依赖关系，manager 负责协调顺序。

---

## 参考资料

- [OpenClaw 多 Agent 路由](/concepts/multi-agent)
- [Agent 间通信](/tools/agent-send)
- [会话管理](/concepts/session)
- [共享知识库设置](/skills/agent-gener#shared-knowledge-base)

---

**文档版本**: v1.0  
**创建时间**: 2026-04-08  
**维护者**: agent-gener skill team
