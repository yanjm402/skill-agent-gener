# 故障排查指南

**快速定位和解决问题**  
**版本**: v1.0  
**适配**: agent-gener v3.3+

---

## 🔍 问题分类

### Gateway 问题
- [Gateway 无法启动](#gateway-无法启动)
- [Gateway 频繁重启](#gateway-频繁重启)
- [端口被占用](#端口被占用)

### Agent 问题
- [Agent 不响应消息](#agent-不响应消息)
- [多个 agent 同时响应](#多个 agent 同时响应)
- [Agent 响应错误](#agent-响应错误)

### 飞书问题
- [飞书机器人不在线](#飞书机器人不在线)
- [收不到飞书消息](#收不到飞书消息)
- [飞书消息发送失败](#飞书消息发送失败)

### 配置问题
- [bindings 配置无效](#bindings-配置无效)
- [模型配置错误](#模型配置错误)
- [群组路由不工作](#群组路由不工作)

### 协作问题
- [任务派发失败](#任务派发失败)
- [sessions_send 不工作](#sessions-send不工作)
- [任务看板不更新](#任务看板不更新)

---

## Gateway 问题

### Gateway 无法启动

**症状**:
```
openclaw gateway restart
→ Gateway aborted: config is invalid
```

**排查步骤**:

1. **检查配置语法**
   ```bash
   # 验证 JSON 格式
   cat ~/.openclaw/openclaw.json | python3 -m json.tool
   ```

2. **运行诊断**
   ```bash
   openclaw doctor --fix
   ```

3. **查看详细错误**
   ```bash
   openclaw logs --tail 100
   ```

**常见问题**:
- JSON 格式错误（缺少逗号、引号）
- bindings 配置格式不正确
- 模型 ID 不存在

**解决方案**:
```bash
# 备份当前配置
cp ~/.openclaw/openclaw.json ~/.openclaw/openclaw.json.bak

# 使用默认配置
openclaw doctor --fix

# 重启
openclaw gateway restart
```

---

### Gateway 频繁重启

**症状**:
- Gateway 启动几秒后自动退出
- 日志中出现重复的错误信息

**排查步骤**:

1. **检查日志**
   ```bash
   tail -f /tmp/openclaw/openclaw-*.log
   ```

2. **检查资源**
   ```bash
   # 内存使用
   ps aux | grep openclaw
   
   # 端口占用
   lsof -i :18789
   ```

**解决方案**:
```bash
# 停止所有 gateway 进程
pkill -f openclaw

# 清理锁文件
rm -rf ~/.openclaw/agents/*/sessions/*.lock

# 重启
openclaw gateway restart
```

---

### 端口被占用

**症状**:
```
Error: Port 18789 is already in use
```

**解决方案**:

```bash
# 方法 1: 查找并终止占用进程
lsof -i :18789
kill -9 <PID>

# 方法 2: 更改端口
# 编辑 ~/.openclaw/openclaw.json
{
  "gateway": {
    "port": 18790  # 改用其他端口
  }
}

# 重启
openclaw gateway restart
```

---

## Agent 问题

### Agent 不响应消息

**症状**:
- 在群里发消息，agent 没有任何反应

**排查步骤**:

1. **检查 agent 状态**
   ```bash
   openclaw agents list
   ```

2. **检查 bindings**
   ```bash
   openclaw agents bindings
   ```

3. **检查飞书配置**
   ```bash
   openclaw channels list
   ```

4. **查看日志**
   ```bash
   openclaw logs --follow | grep <agentId>
   ```

**常见问题**:

| 问题 | 检查项 | 解决方案 |
|------|--------|---------|
| 飞书应用未发布 | 飞书开放平台 | 发布应用 |
| 机器人未入群 | 飞书群成员 | 拉入机器人 |
| bindings 不匹配 | openclaw.json | 修正群 ID |
| 提及门控启用 | 群组配置 | @agent 或关闭门控 |

**解决方案**:
```bash
# 验证配置
openclaw agents bindings

# 检查群组 ID 是否正确
# 在群里@机器人，然后查看日志
openclaw logs --follow | grep chat_id

# 重启 gateway
openclaw gateway restart
```

---

### 多个 agent 同时响应

**症状**:
- 在群里发一条消息，多个 agent 同时回复

**原因**:
- 提及门控未启用
- bindings 配置重复

**解决方案**:

```json
// 启用提及门控
{
  "channels": {
    "feishu": {
      "groups": {
        "oc_GROUP_ID": {
          "requireMention": true  // 确保设置为 true
        }
      }
    }
  }
}
```

```bash
# 重启生效
openclaw gateway restart
```

---

### Agent 响应错误

**症状**:
- Agent 回复内容不正确
- Agent 无法执行任务

**排查步骤**:

1. **检查模型配置**
   ```bash
   cat ~/.openclaw/agents/<agentId>/agent/models.json
   ```

2. **检查 HEARTBEAT.md**
   ```bash
   cat ~/.openclaw/workspace_<agentId>/HEARTBEAT.md
   ```

3. **查看会话历史**
   ```bash
   openclaw agents list --sessions
   ```

**解决方案**:
```bash
# 重置 agent 会话
# 在聊天中发送 /reset

# 更新 HEARTBEAT.md
# 编辑 ~/.openclaw/workspace_<agentId>/HEARTBEAT.md

# 重启
openclaw gateway restart
```

---

## 飞书问题

### 飞书机器人不在线

**症状**:
- 飞书群里看不到机器人
- @机器人提示用户不存在

**解决方案**:

1. **检查应用状态**
   - 登录飞书开放平台
   - 确认应用已发布

2. **重新拉入机器人**
   - 在群里移除机器人
   - 重新添加机器人

3. **检查权限**
   ```bash
   openclaw channels list
   ```

---

### 收不到飞书消息

**症状**:
- 在飞书发消息，OpenClaw 没有反应

**排查步骤**:

1. **检查 WebSocket 连接**
   ```bash
   openclaw logs --follow | grep websocket
   ```

2. **检查事件订阅**
   - 飞书开放平台 → 事件订阅
   - 确认 `im.message.receive_v1` 已添加

3. **检查长连接**
   - 确认使用 **长连接** 模式
   - Gateway 必须正在运行

**解决方案**:
```bash
# 重启 gateway
openclaw gateway restart

# 检查日志
openclaw logs --follow | grep feishu
```

---

### 飞书消息发送失败

**症状**:
- Agent 回复消息时出错
- 日志显示发送失败

**排查步骤**:

1. **检查权限**
   - 确认有 `im:message:send_as_bot` 权限

2. **检查配额**
   ```bash
   openclaw logs | grep "rate limit"
   ```

**解决方案**:
```bash
# 等待配额恢复（通常 1 分钟）
# 或联系飞书提升配额
```

---

## 配置问题

### bindings 配置无效

**症状**:
```
Invalid config at ~/.openclaw/openclaw.json:
- bindings.0: Invalid input
```

**常见错误**:

1. **peer.kind 错误**
   ```json
   // ❌ 错误
   "peer": { "kind": "dm" }
   
   // ✅ 正确（飞书）
   "peer": { "kind": "direct" }
   ```

2. **缺少必填字段**
   ```json
   // ❌ 错误
   {
     "agentId": "manager",
     "match": {
       "channel": "feishu"
     }
   }
   
   // ✅ 正确
   {
     "agentId": "manager",
     "match": {
       "channel": "feishu",
       "accountId": "manager-feishu-account",
       "peer": { "kind": "group", "id": "oc_xxx" }
     }
   }
   ```

**解决方案**:
```bash
# 使用验证工具
./scripts/validate-config.sh

# 或参考配置示例
cat references/multi-agent-collaboration-best-practices.md
```

---

### 模型配置错误

**症状**:
```
Model not found: modelstudio/invalid-model
```

**解决方案**:

```bash
# 检查可用模型
cat ~/.openclaw/openclaw.json | grep -A 20 '"models"'

# 修正配置
# 编辑 ~/.openclaw/agents/<agentId>/agent/models.json

# 推荐模型：
# - manager: qwen3.5-plus
# - coder: qwen3-coder-next
# - researcher: qwen3-max
# - editor: qwen3-max
```

---

### 群组路由不工作

**症状**:
- 配置了 bindings，但消息路由不正确

**排查步骤**:

1. **验证群 ID**
   ```bash
   # 在群里@机器人
   # 查看日志中的 chat_id
   openclaw logs --follow | grep chat_id
   ```

2. **检查 bindings 顺序**
   - 更具体的绑定应该放在前面
   - peer 匹配优先于 accountId

**解决方案**:
```json
{
  "bindings": [
    // ✅ 具体的绑定在前
    {
      "agentId": "manager",
      "match": {
        "peer": { "kind": "group", "id": "oc_SPECIFIC" }
      }
    },
    // ✅ 通用的绑定在后
    {
      "agentId": "manager",
      "match": {
        "accountId": "manager-feishu-account"
      }
    }
  ]
}
```

---

## 协作问题

### 任务派发失败

**症状**:
- manager 没有派发任务给其他 agent
- 任务看板不更新

**排查步骤**:

1. **检查 agentToAgent 配置**
   ```bash
   cat ~/.openclaw/openclaw.json | grep -A 5 "agentToAgent"
   ```

2. **检查 sessions_send**
   ```bash
   # 查看 manager 的 TOOLS.md
   cat ~/.openclaw/workspace_manager/TOOLS.md
   ```

**解决方案**:

```json
// 确保启用 agentToAgent
{
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "manager", "researcher", "editor", "coder"]
    }
  }
}
```

---

### sessions_send 不工作

**症状**:
- manager 调用 sessions_send 但没有效果

**排查步骤**:

1. **检查目标 agent 是否存在**
   ```bash
   openclaw agents list
   ```

2. **检查 sessionKey 格式**
   ```
   正确格式：<agentId>:<sessionType>
   例如：researcher:main
   ```

**解决方案**:
```bash
# 验证 sessionKey
# 在 manager 聊天中测试
sessions_send(sessionKey="researcher:main", message="测试消息")
```

---

### 任务看板不更新

**症状**:
- 任务完成了，但 tasks.md 没有更新

**原因**:
- agent 没有写入权限
- 路径配置错误

**解决方案**:

```json
// 确保 agent 可以访问 shared/
{
  "tools": {
    "fs": {
      "workspaceOnly": false,
      "allowPaths": ["/Users/your-username/.openclaw/shared"]
    }
  }
}
```

---

## 🔧 通用排查命令

```bash
# 1. 检查配置
openclaw doctor

# 2. 查看 agent 列表
openclaw agents list

# 3. 查看 bindings
openclaw agents bindings

# 4. 查看渠道状态
openclaw channels status

# 5. 查看日志
openclaw logs --follow

# 6. 查看特定 agent 日志
openclaw logs --follow | grep <agentId>

# 7. 验证配置
./scripts/validate-config.sh

# 8. 重启 gateway
openclaw gateway restart
```

---

## 📞 获取帮助

### 文档资源
- [快速开始](./QUICKSTART.md)
- [最佳实践](./multi-agent-collaboration-best-practices.md)
- [模型选择](./model-selection-guide.md)

### 社区支持
- Discord: https://discord.com/invite/clawd
- GitHub Issues: 提交问题报告

### 日志文件
- Gateway 日志：`/tmp/openclaw/openclaw-*.log`
- Agent 会话：`~/.openclaw/agents/<agentId>/sessions/`

---

## 🤖 自动诊断工具（v3.5+ 新增）

### 一键诊断

```bash
bash ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh
```

**输出示例**：

```
=== Agent Generator 诊断 v1.0 ===
[1] 配置文件          ✓ JSON 格式正确
[2] Gateway 状态      ✗ gateway 未运行
[3] Agent 工作区      ✓ 6/6 agent 完整
[4] 飞书凭证健康度    ✓ 所有飞书凭证格式正常
[5] 共享知识库        ✓ tasks.md/board.md/feishu_send_group.py 齐全
[6] 网络连通性        ✓ 飞书/OpenAI/ModelStudio 可达
[7] 内存索引状态      ✓ 内存数据库就绪
[8] 端口与进程        ✗ 18789 端口未监听

诊断总结：25/29 通过，4 失败
```

### JSON 输出（供其他工具消费）

```bash
bash diagnose.sh --json | jq
```

---

## 📚 生产案例库（v3.5+ 新增）

> **来源**：基于 5/6 Agent 真实生产经验沉淀

### 案例 1：飞书群发消息全部失败（2026-06-03 复盘）

**症状**：
- Manager 用 `sessions_send` 发飞书群，10/10 失败
- 错误：`error: announce mode requires channel/accountId`

**根因**：
- OpenClaw 5.19 升级引入回归 bug
- `sessions_send + announce` 模式不再自动路由到飞书

**修复**：
1. 绕过 OpenClaw 网关，直接调飞书 API
2. 部署 `~/.openclaw/shared/scripts/feishu_send_group.py` v3
3. 每个 Agent 独立飞书 app + 完整 app secret

**教训**：
- ❌ 不要假设升级后行为一致
- ✅ 升级后必须实跑核心流程
- ✅ 准备"绕过网关"的 fallback 方案

**复用脚本**：
```bash
python3 ~/.openclaw/shared/scripts/feishu_send_group.py \
  manager leader "【节点2-调研】调研完成！"
```

---

### 案例 2：Agent 之间无法通信（agentToAgent 失效）

**症状**：
- Manager `sessions_send` 给 researcher 失败
- 错误：`agent not in allow list`

**根因**：
- `tools.agentToAgent.allow` 列表没包含目标 agent
- 默认 deny 策略生效

**修复**：
```json
{
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "manager", "researcher", "editor", "coder", "designer"]
    }
  }
}
```

---

### 案例 3：飞书凭证"形式上 OK"但实际不可用

**症状**：
- 配置文件里 secret 是 32 位字符串
- 实测发消息：`code 10014: app secret invalid`

**根因**：
- 配置阶段填的是占位符 `<your-app-secret>`（带 `…` 脱敏符）
- 后期补发真实 secret 后才修复

**修复**：
1. 检查所有 secret 字符串，**不能含 `…` 字符**
2. 用 `validate-config.sh --all` 跑凭证预检
3. 实测发一条消息验证（**最可靠**）

**预防**：
```bash
grep -n '…' ~/.openclaw/openclaw.json
```

---

### 案例 4：记忆系统突然不可用（embedding 配额耗尽）

**症状**：
- `memory_search` 报：`index was built for model fts-only, expected text-embedding-3-small`
- 实际错误：`openai embeddings failed: 403 insufficient_quota`

**根因**：
- OpenAI API 配额耗尽
- Embedding 模型没切换到本地或替代品

**临时方案**：
1. 改用 FTS 全文搜索（精度低但可用）
2. 切换到 `modelstudio/text-embedding-v3`（通义千问）

**永久方案**：
1. 充值 OpenAI 配额
2. 部署本地 embedding 服务
3. 多 provider fallback 配置

**检测**：
```bash
openclaw memory status --index
# 查看 Embeddings error 字段
```

---

### 案例 5：新建 Agent 但 WebUI 不显示

**症状**：
- 跑 `scripts/create-agent-with-feishu.sh` 成功
- 重启 gateway 后 WebUI 仍只有旧 agent

**根因**：
1. 没跑 `openclaw agents add`
2. 浏览器缓存旧 agent 列表
3. `openclaw.json` 写入位置不对

**修复**：
```bash
openclaw agents list | grep <new-agent>
openclaw gateway restart
# 清浏览器缓存
```

---

### 案例 6：多 Agent 群聊"全部都响应"（缺少提及门控）

**症状**：
- 在 Team 群发消息，main/manager/researcher 同时回复
- 群被淹没，体验极差

**根因**：
- `feishu.groups.<group_id>.requireMention` 没设
- 所有绑定的 agent 都默认响应

**修复**：
```json
{
  "channels": {
    "feishu": {
      "groups": {
        "oc_xxxxx_team": {
          "requireMention": true
        }
      }
    }
  }
}
```

**主工作群特殊处理**：
- 主工作群（老板+manager）应该 `requireMention: false`
- 协作群（全员）应该 `requireMention: true`

---

### 案例 7：路径文档化但物理目录没建（"幽灵路径"）

**症状**：
- SKILL.md 中引用了 `~/.openclaw/shared/notes/output/`
- 实际运行时报错：`No such file or directory`

**根因**：
- 路径仅在 MEMORY.md/AGENTS.md 文档化
- 没执行 `mkdir -p`

**修复**：
```bash
mkdir -p ~/.openclaw/shared/notes/output
```

**预防规则（来自 2026-06-03 老大决议）**：
1. **路径同步创建规则**：文档化必须 mkdir 同步
2. **派发前实际验证**：必须 read 实际状态
3. **不允许只写文档不 mkdir**

---

### 案例 8：MEMORY.md 旧备注导致"虚假工作"

**症状**：
- MEMORY.md 写着"Manager 待同步 24 步"
- 实际 Manager 早已同步
- Mac 基于过时备注派发重复任务

**根因**：
- "待办/待同步"类备注基于假设而非实际验证写入
- 状态变化后没及时更新

**修复**：
```bash
grep -A 5 "工作流程" /Users/your-username/.openclaw/workspace_manager/AGENTS.md
```

**预防（派发前实际验证实质化规则）**：
1. 不只 read 一行/一段：read 整个文件
2. 不只验证"主路径"：验证"全量数据"
3. 不基于"自报"：独立 read 验证
4. 不"机械执行规则"：要"实质理解"

---

## 🔧 诊断→修复 SOP

```
1. 跑 diagnose.sh
   ↓ 失败项
2. 对照"生产案例库"找根因
   ↓ 找到
3. 按案例 SOP 修复
   ↓
4. 重跑 diagnose.sh 确认通过
   ↓
5. 跑 validate-config.sh --all 二次确认
```

---

**最后更新**: 2026-06-09  
**文档版本**: v1.1（新增自动诊断工具 + 生产案例库 8 个）  
**维护者**: agent-gener skill team
