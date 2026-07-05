# 5 分钟快速开始

**创建你的第一个多 Agent 团队**  
**版本**: v1.0  
**适配**: agent-gener v3.3+

---

## 🎯 本教程将带你完成

- ✅ 创建 2 个 agent（manager + coder）
- ✅ 配置飞书应用
- ✅ 设置群组路由
- ✅ 测试任务派发
- ✅ 配置差异化模型

**预计时间**: 5-10 分钟

---

## 步骤 1: 准备飞书应用 (2 分钟)

### 1.1 创建飞书应用

1. 访问 [飞书开放平台](https://open.feishu.cn/app)
2. 点击 **创建企业应用**
3. 填写应用信息：
   - 名称：`My AI Team`
   - 图标：任选

### 1.2 获取凭证

1. 进入 **凭证与基础信息**
2. 复制：
   - **App ID**: `cli_xxxxx`
   - **App Secret**: `xxxxxx`

### 1.3 配置权限

批量导入以下权限：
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

### 1.4 发布应用

1. 创建版本
2. 提交审核（通常自动通过）

---

## 步骤 2: 创建 Manager Agent (1 分钟)

```bash
# 使用脚本创建 manager agent
./scripts/create-agent-with-feishu.sh \
  --role manager \
  --feishu-app-id cli_xxx \
  --feishu-app-secret xxx \
  --model "modelstudio/qwen3.5-plus"
```

**说明**:
- `--role manager`: 创建项目经理角色
- `--model`: 使用平衡性好的模型

---

## 步骤 3: 创建 Coder Agent (1 分钟)

```bash
# 创建 coder agent，使用代码专用模型
./scripts/create-agent-with-feishu.sh \
  --role coder \
  --feishu-app-id cli_yyy \
  --feishu-app-secret yyy \
  --model "modelstudio/qwen3-coder-next"
```

**说明**:
- `--role coder`: 创建技术员角色
- `--model qwen3-coder-next`: 代码专用模型

---

## 步骤 4: 配置群组路由 (2 分钟)

### 4.1 创建飞书群

1. **主工作群**: 只拉入 manager 的飞书机器人
2. **协作群**: 拉入 manager + coder 的飞书机器人

### 4.2 获取群 ID

在群里 @机器人，然后查看日志：
```bash
openclaw logs --follow | grep chat_id
```

### 4.3 更新配置

编辑 `~/.openclaw/openclaw.json`：

```json
{
  "bindings": [
    {
      "agentId": "manager",
      "match": {
        "channel": "feishu",
        "accountId": "manager-feishu-account",
        "peer": {
          "kind": "group",
          "id": "oc_MAIN_GROUP_ID"
        }
      }
    },
    {
      "agentId": "manager",
      "match": {
        "channel": "feishu",
        "accountId": "manager-feishu-account",
        "peer": {
          "kind": "group",
          "id": "oc_COLLAB_GROUP_ID"
        }
      }
    },
    {
      "agentId": "coder",
      "match": {
        "channel": "feishu",
        "accountId": "coder-feishu-account",
        "peer": {
          "kind": "group",
          "id": "oc_COLLAB_GROUP_ID"
        }
      }
    }
  ],
  "channels": {
    "feishu": {
      "groups": {
        "oc_COLLAB_GROUP_ID": {
          "requireMention": true
        }
      }
    }
  }
}
```

### 4.4 重启 Gateway

```bash
openclaw gateway restart
```

---

## 步骤 5: 测试 (1 分钟)

### 测试 1: 主工作群

在主工作群发消息：
```
@manager 你好
```

**预期**: 只有 manager 响应 ✅

### 测试 2: 协作群

在协作群发消息（不 @）：
```
大家好
```

**预期**: 无人响应（提及门控生效）✅

### 测试 3: 任务派发

在协作群 @manager：
```
@manager 写个 Python 脚本处理 Excel 数据
```

**预期**:
1. manager 识别任务类型
2. 使用 sessions_send 派发给 coder
3. coder 确认任务
4. manager 汇总回复

---

## ✅ 完成！

你现在拥有了：
- ✅ 2 个独立配置的 agent
- ✅ 群组路由和提及门控
- ✅ 任务自动派发机制
- ✅ 差异化模型配置

---

## 📚 下一步

### 学习更多

- [多 Agent 协作最佳实践](./multi-agent-collaboration-best-practices.md)
- [模型选择指南](./model-selection-guide.md)
- [任务派发机制](./multi-agent-collaboration-best-practices.md#agent-间任务派发机制)

### 扩展团队

```bash
# 添加研究员
./scripts/create-agent-with-feishu.sh \
  --role researcher \
  --model "modelstudio/qwen3-max-2026-01-23"

# 添加编辑员
./scripts/create-agent-with-feishu.sh \
  --role editor \
  --model "modelstudio/qwen3-max-2026-01-23"

# 批量配置模型
./scripts/configure-agent-models.sh --preset
```

### 配置任务看板

创建 `~/.openclaw/shared/tasks.md`：

```markdown
# 任务看板

## ➡ 进行中

## ✅ 已完成

## ⏳ 待开始
```

---

## 🆘 遇到问题？

### Gateway 无法启动
```bash
openclaw doctor --fix
openclaw gateway restart
```

### Agent 不响应
1. 检查飞书应用已发布
2. 检查群组已拉入机器人
3. 检查 bindings 配置正确
4. 查看日志：`openclaw logs --follow`

### 模型配置无效
```bash
# 验证配置
openclaw agents list
# 检查模型是否在配置中
cat ~/.openclaw/agents/coder/agent/models.json
```

### 更多帮助
- [故障排查指南](./TROUBLESHOOTING.md)
- [常见问题 FAQ](./multi-agent-collaboration-best-practices.md#常见问题)

---

**最后更新**: 2026-04-08  
**文档版本**: v1.0  
**维护者**: agent-gener skill team
