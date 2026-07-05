# AI 大模型选择指南

**为不同角色的 Agent 匹配最适合的模型**  
**版本**: v1.0  
**更新**: 2026-04-08

---

## 🎯 为什么需要差异化模型配置？

不同的 AI 模型有不同的专长：

| 能力维度 | 说明 |
|---------|------|
| **代码能力** | 编程、调试、代码审查 |
| **写作能力** | 文案创作、编辑校对、故事叙述 |
| **分析能力** | 逻辑推理、数据分析、调研报告 |
| **多模态** | 图片理解、视频分析、视觉设计 |
| **响应速度** | 快速回复 vs 深度思考 |
| **上下文长度** | 处理长文档的能力 |
| **成本** | 每百万 token 的价格 |

为不同角色的 Agent 匹配专用模型，可以：
- ✅ 提升任务完成质量
- ✅ 优化成本效益
- ✅ 提高响应速度
- ✅ 发挥各模型专长

---

## 📊 主流模型能力对比

### 模型能力雷达图

```
代码能力    写作能力    分析能力    多模态    速度    成本
─────────────────────────────────────────────────────
qwen3.5-plus     ★★★★    ★★★★    ★★★★    ★★★    ★★★★   免费
qwen3-max        ★★★☆    ★★★★★   ★★★★★   ★★★    ★★★☆   免费
qwen3-coder-next ★★★★★   ★★★☆    ★★★★    ★★☆   ★★★★   免费
MiniMax-M2.5     ★★★★    ★★★★    ★★★★★   ★★★★  ★★★☆   免费
kimi-k2.5        ★★★☆    ★★★★    ★★★★    ★★★★  ★★★★   免费
glm-5            ★★★★    ★★★☆    ★★★★    ★★★    ★★★★★  免费
```

---

## 🎓 按角色推荐模型

### 📋 管理类 (manager)

**需求特点：**
- 任务分解和协调
- 多轮对话管理
- 上下文理解能力强
- 需要平衡速度和质量

**推荐模型：**
| 模型 | 理由 | 优先级 |
|------|------|--------|
| `qwen3.5-plus` | 平衡性好，速度快，上下文长 | ⭐⭐⭐⭐⭐ |
| `qwen3-max` | 理解能力最强，适合复杂协调 | ⭐⭐⭐⭐ |
| `kimi-k2.5` | 长文本处理优秀 | ⭐⭐⭐⭐ |

**配置示例：**
```json
{
  "model": {
    "primary": "modelstudio/qwen3.5-plus"
  }
}
```

---

### 🔍 调研类 (researcher)

**需求特点：**
- 信息搜集和整理
- 数据分析能力
- 逻辑推理能力强
- 需要处理大量文本

**推荐模型：**
| 模型 | 理由 | 优先级 |
|------|------|--------|
| `qwen3-max` | 分析能力最强，深度思考 | ⭐⭐⭐⭐⭐ |
| `MiniMax-M2.5` | 逻辑推理优秀，擅长总结 | ⭐⭐⭐⭐⭐ |
| `kimi-k2.5` | 长文档处理，信息提取 | ⭐⭐⭐⭐ |

**配置示例：**
```json
{
  "model": {
    "primary": "modelstudio/qwen3-max-2026-01-23"
  }
}
```

---

### ✍️ 写作类 (editor)

**需求特点：**
- 文案创作能力
- 语言流畅度
- 文风多样性
- 编辑校对能力

**推荐模型：**
| 模型 | 理由 | 优先级 |
|------|------|--------|
| `qwen3-max` | 写作能力最强，文采好 | ⭐⭐⭐⭐⭐ |
| `qwen3.5-plus` | 写作流畅，速度快 | ⭐⭐⭐⭐ |
| `MiniMax-M2.5` | 创意写作优秀 | ⭐⭐⭐⭐ |

**配置示例：**
```json
{
  "model": {
    "primary": "modelstudio/qwen3-max-2026-01-23"
  }
}
```

---

### 💻 技术类 (coder)

**需求特点：**
- 代码生成能力
- 调试和排错
- 代码审查
- 多种编程语言支持

**推荐模型：**
| 模型 | 理由 | 优先级 |
|------|------|--------|
| `qwen3-coder-next` | 专为代码优化，支持多种语言 | ⭐⭐⭐⭐⭐ |
| `qwen3-coder-plus` | 代码能力强，上下文长 | ⭐⭐⭐⭐⭐ |
| `qwen3.5-plus` | 代码能力不错，通用性好 | ⭐⭐⭐⭐ |

**配置示例：**
```json
{
  "model": {
    "primary": "modelstudio/qwen3-coder-next"
  }
}
```

---

### 🎨 设计类 (designer)

**需求特点：**
- 图片理解能力
- 视觉设计建议
- 多模态处理
- 创意构思

**推荐模型：**
| 模型 | 理由 | 优先级 |
|------|------|--------|
| `qwen3.5-plus` | 支持图片输入，理解能力强 | ⭐⭐⭐⭐⭐ |
| `kimi-k2.5` | 多模态处理优秀 | ⭐⭐⭐⭐ |
| `MiniMax-M2.5` | 创意能力强 | ⭐⭐⭐⭐ |

**配置示例：**
```json
{
  "model": {
    "primary": "modelstudio/qwen3.5-plus"
  }
}
```

---

### 🎬 视频类 (video-editor)

**需求特点：**
- 视频内容理解
- 脚本创作
- 剪辑建议
- 多模态分析

**推荐模型：**
| 模型 | 理由 | 优先级 |
|------|------|--------|
| `qwen3.5-plus` | 支持视频输入，理解能力强 | ⭐⭐⭐⭐⭐ |
| `MiniMax-M2.5` | 多模态处理优秀 | ⭐⭐⭐⭐ |
| `qwen3-max` | 脚本创作能力强 | ⭐⭐⭐⭐ |

**配置示例：**
```json
{
  "model": {
    "primary": "modelstudio/qwen3.5-plus"
  }
}
```

---

### 📊 数据分析类 (analyst)

**需求特点：**
- 数据处理能力
- 统计分析
- 图表解读
- 逻辑推理

**推荐模型：**
| 模型 | 理由 | 优先级 |
|------|------|--------|
| `MiniMax-M2.5` | 逻辑推理最强，擅长分析 | ⭐⭐⭐⭐⭐ |
| `qwen3-max` | 深度思考能力强 | ⭐⭐⭐⭐⭐ |
| `qwen3.5-plus` | 数据处理能力好 | ⭐⭐⭐⭐ |

**配置示例：**
```json
{
  "model": {
    "primary": "modelstudio/MiniMax-M2.5"
  }
}
```

---

### 🎯 运营类 (operator)

**需求特点：**
- 多任务处理
- 快速响应
- 社交媒体理解
- 数据分析

**推荐模型：**
| 模型 | 理由 | 优先级 |
|------|------|--------|
| `qwen3.5-plus` | 速度快，平衡性好 | ⭐⭐⭐⭐⭐ |
| `glm-5` | 响应速度快 | ⭐⭐⭐⭐ |
| `kimi-k2.5` | 多任务处理优秀 | ⭐⭐⭐⭐ |

**配置示例：**
```json
{
  "model": {
    "primary": "modelstudio/qwen3.5-plus"
  }
}
```

---

## 🔧 配置方法

### 方式 1：创建时指定（推荐）

使用 `create-agent-with-feishu.sh` 时添加 `--model` 参数：

```bash
# 创建 coder agent，使用代码专用模型
scripts/create-agent-with-feishu.sh \
  --role coder \
  --feishu-app-id cli_xxx \
  --feishu-app-secret xxx \
  --model "modelstudio/qwen3-coder-next"

# 创建 researcher agent，使用分析能力强的模型
scripts/create-agent-with-feishu.sh \
  --role researcher \
  --feishu-app-id cli_yyy \
  --feishu-app-secret yyy \
  --model "modelstudio/qwen3-max-2026-01-23"
```

### 方式 2：修改配置文件

创建后修改 agent 的 `openclaw.json`：

```json
{
  "agentId": "coder",
  "workspace": "/Users/your-username/.openclaw/workspace_coder",
  "model": {
    "primary": "modelstudio/qwen3-coder-next"
  },
  "models": {
    "modelstudio/qwen3-coder-next": {
      "alias": "Qwen-Coder"
    },
    "modelstudio/qwen3.5-plus": {
      "alias": "Qwen"
    }
  }
}
```

### 方式 3：批量创建时配置

使用 `batch-create.sh` 时为每个 agent 指定模型：

```json
{
  "agents": [
    {
      "role": "manager",
      "feishuAppId": "cli_mgr",
      "feishuAppSecret": "mgr_secret",
      "model": "modelstudio/qwen3.5-plus"
    },
    {
      "role": "researcher",
      "feishuAppId": "cli_res",
      "feishuAppSecret": "res_secret",
      "model": "modelstudio/qwen3-max-2026-01-23"
    },
    {
      "role": "editor",
      "feishuAppId": "cli_edt",
      "feishuAppSecret": "edt_secret",
      "model": "modelstudio/qwen3-max-2026-01-23"
    },
    {
      "role": "coder",
      "feishuAppId": "cli_cod",
      "feishuAppSecret": "cod_secret",
      "model": "modelstudio/qwen3-coder-next"
    }
  ]
}
```

---

## 📋 自媒体团队推荐配置

### 标准 4 人团队

| 角色 | 推荐模型 | 理由 |
|------|---------|------|
| **manager** | `qwen3.5-plus` | 平衡性好，任务协调 |
| **researcher** | `qwen3-max` | 分析能力强，深度调研 |
| **editor** | `qwen3-max` | 写作能力最强 |
| **coder** | `qwen3-coder-next` | 代码专用模型 |

### 增强 6 人团队

| 角色 | 推荐模型 | 理由 |
|------|---------|------|
| **manager** | `qwen3.5-plus` | 平衡性好 |
| **researcher** | `qwen3-max` | 深度分析 |
| **editor** | `qwen3-max` | 优秀写作 |
| **coder** | `qwen3-coder-next` | 代码专用 |
| **designer** | `qwen3.5-plus` | 多模态支持 |
| **video-editor** | `qwen3.5-plus` | 视频理解 |

### 成本优化配置

如果考虑成本（所有模型目前免费，但未来可能收费）：

| 角色 | 经济模型 | 理由 |
|------|---------|------|
| **manager** | `qwen3.5-plus` | 性价比高 |
| **researcher** | `qwen3.5-plus` | 足够用 |
| **editor** | `qwen3.5-plus` | 写作流畅 |
| **coder** | `qwen3-coder-plus` | 代码专用且便宜 |

---

## ⚙️ 高级配置

### 多模型备用

配置主模型和备用模型：

```json
{
  "model": {
    "primary": "modelstudio/qwen3-coder-next",
    "fallback": ["modelstudio/qwen3.5-plus", "modelstudio/qwen3-coder-plus"]
  }
}
```

### 按任务类型选择模型

在 agent 的 `TOOLS.md` 中配置：

```markdown
## 模型使用策略

- **代码任务**: 使用 `qwen3-coder-next`
- **文档任务**: 使用 `qwen3.5-plus`
- **复杂分析**: 使用 `qwen3-max`
```

### 模型切换命令

在聊天中使用命令切换模型：

```
/model qwen3-coder-next
/model list
```

---

## 📊 性能对比

### 响应速度（相对值）

| 模型 | 速度 | 适合场景 |
|------|------|---------|
| `glm-5` | ⭐⭐⭐⭐⭐ | 快速问答 |
| `qwen3.5-plus` | ⭐⭐⭐⭐⭐ | 日常任务 |
| `qwen3-coder-next` | ⭐⭐⭐⭐ | 代码任务 |
| `kimi-k2.5` | ⭐⭐⭐⭐ | 长文本 |
| `qwen3-max` | ⭐⭐⭐ | 深度思考 |
| `MiniMax-M2.5` | ⭐⭐⭐ | 复杂分析 |

### 上下文长度

| 模型 | 上下文窗口 | 适合场景 |
|------|-----------|---------|
| `qwen3.5-plus` | 1M tokens | 超长文档 |
| `qwen3-coder-plus` | 1M tokens | 大型项目 |
| `MiniMax-M2.5` | 1M tokens | 多文档分析 |
| `kimi-k2.5` | 262K tokens | 长文档 |
| `qwen3-max` | 262K tokens | 深度分析 |
| `qwen3-coder-next` | 262K tokens | 代码项目 |

---

## 🎯 选择建议

### 根据预算选择

**预算充足：**
- 所有 agent 都使用最强模型 (`qwen3-max`)

**平衡配置：**
- manager: `qwen3.5-plus`（快速响应）
- 核心 agent: `qwen3-max`（高质量输出）
- 专用 agent: 专用模型（coder 用 `qwen3-coder-next`）

**成本敏感：**
- 所有 agent 使用 `qwen3.5-plus`（目前免费且性能好）

### 根据团队规模选择

**小型团队 (1-3 人)：**
- 统一使用 `qwen3.5-plus`，简化管理

**中型团队 (4-6 人)：**
- 按角色分配专用模型
- manager 和核心角色用 `qwen3-max`

**大型团队 (7+ 人)：**
- 严格按需分配
- 考虑成本和性能平衡

---

## 🔍 常见问题

### Q: 可以为一个 agent 配置多个模型吗？

**A:** 可以！在 `openclaw.json` 中配置多个模型，使用时通过 `/model` 命令切换。

### Q: 如何知道哪个模型最适合我的需求？

**A:** 先使用推荐配置，然后根据实际效果调整。记录不同模型的表现，找到最优解。

### Q: 模型配置后还能修改吗？

**A:** 可以！修改 `openclaw.json` 后重启 Gateway 即可：
```bash
openclaw gateway restart
```

### Q: 不同模型的成本差异大吗？

**A:** 目前所有模型都免费。未来如果收费，建议根据 ROI 选择。

### Q: 如何测试不同模型的效果？

**A:** 创建测试任务，用不同模型处理，对比输出质量和速度。

---

## 📝 配置检查清单

创建多 agent 团队时：

- [ ] 分析每个 agent 的职责和能力需求
- [ ] 根据推荐选择适合的模型
- [ ] 在创建时通过 `--model` 参数指定
- [ ] 或在创建后修改 `openclaw.json`
- [ ] 重启 Gateway 使配置生效
- [ ] 测试模型效果
- [ ] 根据实际使用情况调整

---

## 📚 参考资料

- [OpenClaw 模型配置](/gateway/configuration)
- [多 Agent 路由](/concepts/multi-agent)
- [Model Studio 文档](https://help.aliyun.com/zh/model-studio)

---

**文档版本**: v1.0  
**创建时间**: 2026-04-08  
**适配版本**: agent-gener v3.3+  
**维护者**: agent-gener skill team
