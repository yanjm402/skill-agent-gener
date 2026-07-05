# 6 人技术研发团队模板

> **配置示例**：展示如何用 agent-gener 技能配置 6 个 agent 的技术研发团队

## 🎯 角色结构

| 角色 | Agent ID | 推荐模型 |
|------|----------|----------|
| 协调 | `main` | qwen3.5-plus |
| PM | `manager` | qwen3.5-plus |
| 架构师 | `architect` | qwen3-max |
| 开发者 | `coder` | qwen3-coder-next |
| 测试 | `tester` | qwen3-coder-next |
| 运维 | `ops` | qwen3.5-plus |

## 🔧 配置说明

- **开发群**（老板+PM+全员）：`oc_xxxx_dev`
- **告警群**（ops+PM）：`oc_xxxx_alert`
- **群组路由**：
  - `manager` / `architect` / `coder` / `tester` 绑开发群
  - `ops` 绑两个群（开发群 + 告警群）
- **提及门控**：
  - 开发群 `requireMention: true`
  - 告警群 `requireMention: false`（ops 自动响应告警）

## 🚀 快速部署

```bash
cp examples/6-person-tech-team/configs/openclaw.json ~/.openclaw/
# 编辑替换占位符
bash examples/6-person-tech-team/scripts/setup.sh
openclaw gateway restart
```

## 🔗 相关文档

- 配置模板：`configs/openclaw.json`
- 通用文档：`../../references/multi-agent-collaboration-best-practices.md`
