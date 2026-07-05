# 生产实战优化沉淀（v3.5+ 新增）

> **来源**：基于 5/6 Agent 真实生产经验（2026-04 ~ 2026-06）

本文档汇总了生产中验证有效的 4 项优化建议、24 步工作流、飞书群发能力恢复方案。可作为多 agent 协作的"参考架构"。

---

## 🎯 4 项优化建议（老大 2026-06-03 拍板）

### ① 派发时附"验收标准清单"

**问题**：PM 派发任务"模糊"，Agent 完成后才发现理解错。

**解决方案**：
- 每个派发消息**必须**含 4 件套：
  1. 任务描述
  2. 时限
  3. 交付路径（绝对路径）
  4. 验收标准（可勾选 checklist）

**模板**：
```markdown
【节点X-任务名】
📋 任务：[一句话描述]
⏰ 时限：X 分钟
📁 交付：[绝对路径]
✅ 验收标准：
  - [ ] 可验证标准 1
  - [ ] 可验证标准 2
  - [ ] 可验证标准 3
🔗 相关材料：[链接]
```

**效果**：返工率降低 50%+

---

### ② 凭据预检环节

**问题**：派发时才发现飞书 app secret 不可用，阻塞 10+ 分钟。

**解决方案**：
- 每次派发前跑 `validate-config.sh --all`（自动凭证预检）
- 检查项：
  - App ID 格式（`cli_` 开头）
  - App Secret 长度（≥ 30 字符）
  - **不含 `…` 脱敏符**（占位符）
- **每月**轮换一次 secret

**预检脚本调用**：
```bash
bash scripts/validate-config.sh --all
# 输出: 凭证预检（来自 4 项优化建议 ②）
```

**注意**：验证 ≠ 实测。最终仍需实发一条消息确认。

---

### ③ 复盘触发器

**问题**：节点 2-xxx 验收后，没有强制写复盘，导致 reports/ 断档。

**解决方案**：
- 每次节点 2 验收**强制**写 5 分钟复盘
- 复盘文件命名：`reports/heartbeat_<角色>_YYYY-MM-DD_HH-MM.md`
- 复盘内容：
  - 任务回顾（1 段）
  - 关键收获（3-5 条 bullet）
  - 改进建议（1-2 条）

**写入位置**：
- PM 复盘：`~/.openclaw/workspace_manager/MEMORY.md`
- 各 Agent 复盘：各自 `MEMORY.md` 末尾追加

**效果**：知识持续沉淀，避免重复踩坑

---

### ④ 断档预警机制

**问题**：任务派发后 2 小时无进展，团队 / 老板都不知道。

**解决方案**：
- 派发时记录派发时间
- 30 分钟 / 2 小时 / 4 小时三档检查点
- 超过**无进展 → 主动核查 → 立即汇报**
- 派发方（PM/Mac）**主动**推 Manager 询问

**Mac 主动核查节奏**（来自 Mac 角色硬性规则）：

| 时点 | 动作 |
|------|------|
| 派发时 | 记录派发时间 |
| +30min | 第一次核查（ls -la + sessions_list） |
| +60min | 第二次核查（如无进展立即汇报老大） |
| +120min | 第三次核查（必须给老大明确状态） |
| 任务完成 | 5 分钟内汇报老大 |
| 任何阻塞 | 5 分钟内汇报老大 |

**核心原则**：**绝不让老大问"在吗"才汇报**。

---

## 🔄 24 步标准工作流程（v3.5+ 推荐）

> **来源**：2026-06-02 升级版，4 个月实战沉淀

| # | 步骤 | 负责方 | 节点 |
|---|------|--------|------|
| 1 | 老板下达任务 | 老板 → PM | — |
| 2 | PM 派发调研（**严禁生成 subagent**） | PM → Researcher | 节点1 |
| 3 | Researcher 执行 + 即刻回复 PM | Researcher | — |
| 4 | PM 验收 → 汇报【节点2-调研】+ 派发写作 | PM | 节点2-调研 |
| 5 | PM 派发写作 | PM → Editor | — |
| 6 | Editor 执行 + 即刻回复 | Editor | — |
| 7 | PM 验收 → 汇报【节点2-写作】 | PM | 节点2-写作 |
| 8 | PM **并行**派发设计 + 技术 | PM → Designer + Coder | — |
| 9 | Designer + Coder 并行执行 | Designer + Coder | — |
| 10 | PM 验收 → 汇报【节点2-设计+技术】 | PM | 节点2-设计+技术 |
| 11 | PM 派发图文 + 代码整合 | PM → Coder | — |
| 12 | Coder 整合 + 即刻回复 | Coder | — |
| 13 | PM 验收 → 汇报【节点2-整合】 | PM | 节点2-整合 |
| 14 | PM 派发飞书文档排版 | PM → Coder | — |
| 15 | Coder 飞书排版 + 即刻回复 | Coder | — |
| 16 | PM 验收 → 汇报【节点2-飞书排版】+【节点4】 | PM | 节点2-飞书排版+节点4 |
| 17 | PM 等待老板审核验收 | PM | — |
| 18 | 🆕 PM 派发飞书→公众号 inline-HTML 转换 | PM → Coder | — |
| 19 | 🆕 Coder 执行转换 + 即刻回复 | Coder | — |
| 20 | 🆕 PM 验收 → 汇报【节点2-转换】 | PM | 节点2-转换 |
| 21 | PM 派发公众号上传 | PM → Coder | — |
| 22 | Coder 上传 + 即刻回复 | Coder | — |
| 23 | PM 验收 → 汇报【节点5】 | PM | 节点5 |
| 24 | PM 等待老板最终确认 → 任务结束 | PM | — |

**关键升级点**（v3.4 → v3.5）：
- 新增节点 18-20：**飞书→公众号 inline-HTML 转换**独立环节
- 修复"飞书排版好看但公众号效果差"的两条独立路径问题
- 飞书排版与公众号排版**解耦**，各自优化

**飞书原生块 → 公众号 inline-HTML 映射**：

| 飞书原生块 | 公众号等价物 |
|-----------|--------------|
| `heading1/2/3` | `<h2 style="...">` / `<h3 style="...">` |
| `text` | `<p style="...">` |
| `bullet` | `<ul><li>...</li></ul>` |
| `code` | `<section style="background:#f5f5f5;padding:12px;...">` |
| `quote` | `<blockquote style="border-left:3px solid #ddd;...">` |
| `divider` | `<hr style="border:0;border-top:1px solid #eee;...">` |
| `image` | `<img style="width:100%;display:block;">` |

---

## 📡 飞书群发能力恢复方案（重大生产经验）

### 问题背景
- OpenClaw 5.19 升级（5/19-5/21）引入回归 bug
- `sessions_send + announce` 模式不再自动路由飞书群
- 影响：5/19-6/2 **14 天断档**

### 解决方案
绕过 OpenClaw 网关，直接调飞书 API：

```python
# ~/.openclaw/shared/scripts/feishu_send_group.py v3
python3 feishu_send_group.py <agent_id> <group_alias> "<消息>"
# 例: python3 feishu_send_group.py manager leader "【节点2-调研】完成"
```

**v3 关键改进**：
- 6 个 Agent 凭证完整（v2 时只有 manager 完整）
- 支持 `leader` / `team` 别名
- 一条命令完成发送

### 复盘教训
- ❌ 升级后**不能**假设行为一致
- ✅ 升级后必须**实跑**核心流程
- ✅ 准备"绕过网关"的 fallback 方案

详见：`references/TROUBLESHOOTING.md` 案例 1

---

## 🛡️ 派发前实际验证实质化规则

**老大 2026-06-03 15:05 决议**：

1. **不只 read 一行/一段**：read **整个 dict/整个文件**
2. **不只验证"主路径"**：验证"全量数据"
3. **不基于"自报"**：不基于 Agent 报告下结论，**独立 read 验证**
4. **不"机械执行规则"**：要"实质理解"

**反面案例**：
- 写 `feishu_send_group.py` v2 时只验证了 manager 凭证，草率下结论"全员恢复"
- 实际只有 manager 完整，其他 5 个是占位符

**正确做法**：
```python
# 验证所有 agent 的凭证长度
import json
with open('openclaw.json') as f:
    d = json.load(f)
for name, acct in d['channels']['feishu']['accounts'].items():
    secret = acct.get('appSecret', '')
    if '…' in secret or len(secret) < 30:
        print(f"⚠ {name}: 凭证异常")
```

---

## 🔒 路径同步创建规则

**老大 2026-06-03 14:57 决议**：

任何"规范路径"必须**文档化 + 物理 mkdir 同步完成**：
1. `mkdir -p <path>` 创建物理目录
2. 在 MEMORY.md/AGENTS.md 文档化
3. 提交后用 `ls` 验证存在

**反面案例**：
- `output/` 路径文档化但没 mkdir
- 直到 14:01 Coder 派发前实际验证才发现并补建

---

## 📊 完整反哺清单

| # | 沉淀物 | 落地位置 |
|---|--------|----------|
| ① | 派发验收标准清单 | 4 件套派发模板（已纳入 v3.5） |
| ② | 凭据预检 | `validate-config.sh` v2.0 新增 |
| ③ | 复盘触发器 | 各 Agent HEARTBEAT.md |
| ④ | 断档预警 | Mac 主动核查节奏（已纳入） |
| ⑤ | 24 步工作流 | 本文档（PRODUCTION-OPTIMIZATIONS.md） |
| ⑥ | 飞书群发能力 | `feishu_send_group.py` v3 |
| ⑦ | 飞书→公众号转换 | `examples/wechat-publisher/`（待沉淀） |
| ⑧ | 派发前实际验证实质化 | 本文档（PRODUCTION-OPTIMIZATIONS.md） |
| ⑨ | 路径同步创建 | 本文档（PRODUCTION-OPTIMIZATIONS.md） |
| ⑩ | Mac 主动汇报 | 协调者核心规则（已纳入 MEMORY.md） |

---

**最后更新**: 2026-06-09  
**文档版本**: v1.0  
**维护者**: Mac 协调者（基于老大决议 + 生产复盘）
