# 客户客服团队模板

> **配置示例**：展示如何用 agent-gener 技能配置客服团队

## 🎯 角色结构

| 角色 | Agent ID | 推荐模型 |
|------|----------|----------|
| 协调 | `main` | qwen3.5-plus |
| 工单管理 | `support` | qwen3.5-plus |
| 知识库 | `kb` | qwen3-max |
| 升级处理 | `escalation` | qwen3-max |

## 🔧 配置说明

- **客服群**（全员）：`oc_xxxx_support`
- **老板群**（老板+support+escalation）：`oc_xxxx_boss`
- **群组路由**：
  - `support` / `kb` 绑客服群
  - `escalation` 绑老板群（处理升级问题）
- **提及门控**：
  - 客服群 `requireMention: false`（自动响应用户）
  - 老板群 `requireMention: true`（人工触发升级）

## 🚀 快速部署

```bash
cp examples/customer-service-team/configs/openclaw.json ~/.openclaw/
bash examples/customer-service-team/scripts/setup.sh
openclaw gateway restart
```

## 🔗 相关文档

- 配置模板：`configs/openclaw.json`
- 通用文档：`../../references/multi-agent-collaboration-best-practices.md`
