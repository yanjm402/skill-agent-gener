# Production Lessons Learned - 5 Agent Deployment

**Date**: 2026-04-07  
**Deployment**: main, manager, researcher, editor, coder  
**Status**: Production Ready ✅

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                     OpenClaw Gateway                            │
│  Mode: local · Port: 18789 · Auth: Token                        │
└─────────────────────────────────────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│    main       │   │  researcher   │   │    manager    │
│  (default)    │   │ (dedicated)   │   │ (dedicated)   │
│  cli_a93f...  │   │  cli_a959e... │   │  cli_a9402... │
└───────────────┘   └───────────────┘   └───────────────┘
        │                     │
        ▼                     ▼
┌───────────────┐   ┌───────────────┐
│    coder      │   │    editor     │
│ (dedicated)   │   │ (dedicated)   │
│ cli_a959d...  │   │ cli_a959d...  │
└───────────────┘   └───────────────┘
```

## What Worked Well ✅

### 1. Dedicated Feishu Apps Per Agent

**Decision**: Each agent has its own Feishu application with unique credentials.

**Benefits**:
- Complete isolation of conversations
- No cross-talk between agents
- Independent rate limits
- Clear audit trail per agent
- Easy to revoke individual agent access

**Configuration**:
```json
{
  "channels": {
    "feishu": {
      "accounts": {
        "default": {"appId": "cli_a93f...", "appSecret": "..."},
        "researcher-feishu-account": {"appId": "cli_a959e...", "appSecret": "..."},
        "manager-feishu-account": {"appId": "cli_a9402...", "appSecret": "..."},
        "coder-feishu-account": {"appId": "cli_a959d...", "appSecret": "..."},
        "editor-feishu-account": {"appId": "cli_a959d...", "appSecret": "..."}
      }
    }
  }
}
```

### 2. Consistent Naming Convention

**Pattern**: `<role>-feishu-account`

**Examples**:
- `researcher-feishu-account`
- `manager-feishu-account`
- `coder-feishu-account`
- `editor-feishu-account`

**Benefits**:
- Immediately clear which account belongs to which agent
- Easy to script and automate
- Reduces configuration errors

### 3. Centralized Multi-Account Config

**Decision**: All Feishu accounts in single `openclaw.json` with explicit bindings.

**Benefits**:
- Single source of truth
- Easy to audit all accounts
- Simple to add/remove agents
- Clear binding relationships

### 4. Agent-to-Agent Communication

**Decision**: Enable collaboration with explicit allow lists.

**Configuration**:
```json
{
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "researcher", "manager", "editor", "coder"]
    },
    "sessions": {
      "visibility": "all"
    }
  }
}
```

**Benefits**:
- Agents can delegate tasks
- Share context across specialties
- Collaborative workflows possible

### 5. Comprehensive Validation

**Tool**: `validate-agent.sh`

**Checks**:
- Workspace files present
- MEMORY.md and IDENTITY.md properly configured
- Agent registered in config
- Feishu binding correct
- Credentials secure

**Benefits**:
- Catches issues before they become problems
- Standardized verification process
- Easy to audit

## What We'd Do Differently 💡

### 1. Create delete-agent.sh Earlier

**Problem**: Removing an agent required manual editing of multiple files:
- Remove workspace directory
- Remove agent directory
- Edit openclaw.json (accounts, bindings, agent list)
- Remove credentials

**Solution**: `delete-agent.sh` script with:
- Dry-run mode
- Automatic backup
- Clean config updates
- Single command operation

### 2. Add Batch Operations Sooner

**Problem**: Creating 4 agents (manager, editor, coder, researcher) meant running the same command 4 times with different parameters.

**Solution**: `batch-create.sh` with JSON config:
```json
{
  "agents": [
    {"role": "manager", "feishuAppId": "...", "feishuAppSecret": "..."},
    {"role": "editor", "feishuAppId": "...", "feishuAppSecret": "..."},
    {"role": "coder", "feishuAppId": "...", "feishuAppSecret": "..."},
    {"role": "researcher", "feishuAppId": "...", "feishuAppSecret": "..."}
  ]
}
```

### 3. Better Documentation for Agent-to-Agent

**Problem**: Agent communication configuration wasn't clear initially.

**Solution**: 
- Explicit examples in SKILL.md
- Communication matrix diagram
- Security best practices documented

### 4. Automated Testing

**Problem**: Manual testing of each agent after creation is time-consuming.

**Future Solution**: Integration tests that:
- Send test messages to each agent
- Verify correct agent responds
- Test agent-to-agent communication
- Validate response times

### 5. Config Templates

**Problem**: Each agent's workspace config was slightly different.

**Solution**: Provide ready-to-use templates:
- Customer service bot template
- Research assistant template
- Project manager template
- Coding assistant template

## Security Hardening 🔒

### Lessons Learned

1. **Credential Permissions**: Always use 600 for secrets, 700 for directories
   ```bash
   chmod 600 auth-profiles.json
   chmod 700 workspace_*
   ```

2. **User Allowlists**: Configure `allowed-users.json` per agent
   ```json
   {
     "version": 1,
     "allowFrom": ["ou_your_feishu_user_id"]
   }
   ```

3. **Agent Communication**: Default to explicit allow lists
   - Don't rely on "open" communication
   - Document which agents can talk to which
   - Review periodically

4. **Feishu groupPolicy**: Consider using "allowlist" for production
   - Current deployment uses "open" for flexibility
   - For high-security: switch to "allowlist"

5. **Backup Strategy**: 
   - Backup before deletion
   - Version control for configs
   - Regular snapshots

## Performance Observations 📊

### Gateway Performance

- 5 agents running simultaneously: No noticeable slowdown
- WebSocket connections: Stable
- Memory usage: ~200MB total for all agents

### Response Times

- Average response time: 1-3 seconds
- No significant difference between agents
- Model choice impacts more than agent count

### Scalability

- Current deployment: 5 agents
- Estimated comfortable limit: 10-15 agents
- Beyond that: Consider load balancing

## Operational Tips 🔧

### Daily Operations

1. **Monitor logs**: `openclaw logs --follow`
2. **Check status**: `openclaw status`
3. **Verify bindings**: `openclaw agents bindings`

### Troubleshooting

1. **Agent not responding**:
   - Check gateway status
   - Verify Feishu binding
   - Review logs

2. **Wrong agent responding**:
   - Check bindings
   - Verify Feishu account uniqueness
   - Review binding order

3. **Agent-to-agent not working**:
   - Verify `enabled: true`
   - Check allow lists
   - Restart gateway

### Maintenance

1. **Weekly**: Review logs for errors
2. **Monthly**: Rotate credentials
3. **Quarterly**: Audit agent permissions
4. **As needed**: Update agent configurations

## Future Improvements 🚀

1. **Health Monitoring**: Automated health checks per agent
2. **Auto-Scaling**: Dynamic agent spawning based on load
3. **Enhanced Logging**: Structured logs for better analysis
4. **Dashboard**: Real-time agent status UI
5. **Alerting**: Notify on agent failures

---

## Conclusion

The 5-agent deployment has been successful and stable. The architecture scales well, and the isolation model works as intended. Key success factors:

1. **Dedicated Feishu apps** - Clean isolation
2. **Consistent naming** - Easy management
3. **Centralized config** - Single source of truth
4. **Validation tools** - Catch issues early
5. **Documentation** - Clear operational procedures

The agentGener skill v3.0 incorporates all these lessons and provides a production-ready framework for multi-agent deployments.
