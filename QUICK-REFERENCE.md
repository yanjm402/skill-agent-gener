# Agent Generator Quick Reference

## 🚀 Quick Start

### Create Single Agent
```bash
scripts/create-agent-with-feishu.sh \
  --role customer-service \
  --feishu-app-id cli_app_id \
  --feishu-app-secret app_secret
```

### Create Multiple Agents
```bash
scripts/batch-create.sh --config agents-config.json
```

### Validate Agent
```bash
scripts/validate-agent.sh --role customer-service
```

### Delete Agent
```bash
scripts/delete-agent.sh --role test-agent --dry-run  # Preview first!
scripts/delete-agent.sh --role test-agent            # Then delete
```

---

## 📋 Naming Conventions

| Component | Pattern | Example |
|-----------|---------|---------|
| Role | lowercase, hyphens | `customer-service` |
| Workspace | `workspace_<role>` | `workspace_customer-service` |
| Feishu Account | `<role>-feishu-account` | `customer-service-feishu-account` |
| Agent Dir | `agents/<role>` | `agents/customer-service` |

---

## 🔧 Common Commands

```bash
# List all agents
openclaw agents list

# Check bindings
openclaw agents bindings

# List Feishu accounts
openclaw channels list

# Restart gateway
openclaw gateway restart

# View logs
openclaw logs --follow

# Check status
openclaw status
```

---

## 📁 File Structure

```
~/.openclaw/
├── openclaw.json              # Global config
├── agents/
│   └── <role>/agent/          # Runtime files
│       ├── auth-profiles.json
│       └── models.json
├── workspace_<role>/          # Workspace
│   ├── MEMORY.md
│   ├── IDENTITY.md
│   └── openclaw.json
└── credentials/
    └── <role>/
        └── allowed-users.json
```

---

## 🔐 Security Checklist

- [ ] File permissions: 600 (secrets), 700 (dirs)
- [ ] allowed-users.json configured
- [ ] Feishu app is published
- [ ] Agent-to-agent allow list set
- [ ] Credentials not shared between agents
- [ ] Regular credential rotation planned

---

## 🤝 Agent-to-Agent Config

```json
{
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "manager", "researcher"],
      "deny": ["external-bot"]
    },
    "sessions": {
      "visibility": "all"
    }
  }
}
```

| Setting | Values | Default |
|---------|--------|---------|
| enabled | true/false | true |
| allow | [] | All agents |
| deny | [] | Empty |
| visibility | all/own/none | all |

---

## 🐛 Troubleshooting

| Problem | Solution |
|---------|----------|
| Agent not responding | Check `openclaw agents list`, restart gateway |
| Wrong agent responds | Verify bindings with `openclaw agents bindings` |
| Feishu bot silent | Check app is published, credentials valid |
| A2A not working | Check allow lists, restart gateway |
| Config errors | Run `validate-agent.sh --verbose` |

---

## 📊 Production Tips

1. **Always use dedicated Feishu apps** for production
2. **Run validation** after creating any agent
3. **Backup before deletion** with `--backup` flag
4. **Use dry-run** to preview destructive operations
5. **Document agent responsibilities** in USER.md
6. **Monitor logs regularly** with `openclaw logs --follow`
7. **Rotate credentials quarterly**
8. **Audit permissions monthly**

---

## 📚 Documentation

- **Full Guide**: SKILL.md
- **Lessons Learned**: references/production-lessons-learned.md
- **Examples**: references/batch-config-example.json
- **Changelog**: CHANGELOG.md
- **Optimization Report**: OPTIMIZATION-REPORT.md

---

## 🆘 Getting Help

1. Check validation: `validate-agent.sh --role <role> --verbose`
2. Review logs: `openclaw logs --follow`
3. Consult docs: references/*.md
4. Community: https://discord.com/invite/clawd

---

**Version**: 3.0.0 | **Updated**: 2026-04-07
