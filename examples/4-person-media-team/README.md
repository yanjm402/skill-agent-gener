# 4 人精简团队模板

> **配置示例**：展示如何用 agent-gener 技能配置 4 个 agent 团队

## 🎯 角色结构

| 角色 | Agent ID | 推荐模型 |
|------|----------|----------|
| 协调 | `main` | qwen3.5-plus |
| 项目经理 | `manager` | qwen3.5-plus |
| 调研员 | `researcher` | qwen3-max |
| 写作员 | `editor` | qwen3-max |

## 🔧 配置说明

- **主工作群**（老板+manager）：`oc_xxxxx_main`
- **协作群**（老板+全员）：`oc_xxxxx_team`
- **群组路由**：`manager` 绑两个群，`researcher`/`editor` 绑协作群
- **提及门控**：
  - 主工作群 `requireMention: false`（manager 主动响应老板）
  - 协作群 `requireMention: true`（避免一呼百应）

## 🚀 快速部署

```bash
# 1. 复制配置
cp examples/4-person-media-team/configs/openclaw.json ~/.openclaw/

# 2. 修改飞书 appId/appSecret 和群组 ID
# 编辑 ~/.openclaw/openclaw.json，替换所有占位符

# 3. 一键部署
bash examples/4-person-media-team/scripts/setup.sh

# 4. 重启 gateway
openclaw gateway restart

# 5. 验证
bash ../scripts/validate-config.sh --all
```

## 📋 必备飞书应用

每个 agent 需要独立飞书 app（凭证隔离）：

| Agent | 飞书 App |
|-------|----------|
| main | cli_xxxx_main |
| manager | cli_xxxx_manager |
| researcher | cli_xxxx_researcher |
| editor | cli_xxxx_editor |

## 🔗 相关文档

- 上层配置：`configs/openclaw.json`（含完整路由 + 群组配置）
- 通用文档：`../../references/multi-agent-collaboration-best-practices.md`
