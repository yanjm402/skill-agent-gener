# 任务看板使用指南（v3.5+ 新增）

> **位置**：`~/.openclaw/shared/tasks.md`
> **作用**：团队任务中心、心跳节拍、阻塞预警

---

## 🎯 看板的核心价值

1. **任务流转可视化** — 谁在做什么、卡在哪、谁负责
2. **心跳节拍** — 团队节奏的"心跳"
3. **阻塞预警** — 自动发现超时任务
4. **复盘素材** — 任务完成后回写总结

---

## 📋 看板结构

```markdown
# 任务看板

## 🔥 进行中
- [NODE-2-research] 调研小红书 5 月爆款 | researcher | 截止 10:30
- [NODE-2-design] 出 3 张配图 | designer | 截止 11:00

## ✅ 已完成
- [NODE-1] 老板派发任务 | manager | 09:15

## ⚠️ 阻塞
- [NODE-2-写作] 等待调研交付 | editor | 阻塞时长 25min

## 📅 待办
- [NODE-2-整合] 等待设计+技术完成 | coder | 计划 12:00
```

---

## 🔄 看板更新 SOP

### 派发时（PM 操作）
```bash
# 1. 添加新任务
echo "- [NODE-X-name] 任务描述 | agent | 截止 HH:MM" >> tasks.md

# 2. 同步到协作群
python3 ~/.openclaw/shared/scripts/feishu_send_group.py manager team "📋 [NODE-X] 派发：任务描述"
```

### 执行时（Agent 操作）
```bash
# 1. 状态变更
sed -i 's/- \[NODE-X-name\].*/- [NODE-X-name] [IN_PROGRESS] 任务描述 | agent | 已开始 HH:MM/' tasks.md
```

### 完成时
```bash
# 1. 移到已完成
sed -i '/^- \[NODE-X-name\]/d' tasks.md
echo "## ✅ 已完成" >> tasks.md
# 或手动编辑
```

### 阻塞时
```bash
# 1. 移到阻塞区
echo "- [NODE-X-name] ⚠️ 阻塞描述 | agent | 阻塞时长 Xmin" >> tasks.md
# 2. 立即汇报 Leader 群
python3 ~/.openclaw/shared/scripts/feishu_send_group.py agent leader "🚨 [NODE-X] 阻塞：原因"
```

---

## 🚨 阻塞预警机制

### 自动检测（建议加 cron）
```bash
# 每 30 分钟跑一次
*/30 * * * * /Users/your-username/.openclaw/shared/scripts/check-stale-tasks.sh
```

`check-stale-tasks.sh` 逻辑：
1. 读取 tasks.md
2. 找出"进行中"且开始时间 > 30 分钟的任务
3. 自动推送"阻塞预警"到 Manager

### 手动检查
```bash
# Mac 主动核查（每 30 分钟）
cat ~/.openclaw/shared/tasks.md | grep "IN_PROGRESS"
```

---

## 📊 看板统计指标

| 指标 | 计算 | 健康值 |
|------|------|--------|
| 平均完成时间 | (完成时间 - 派发时间) 平均 | < 60min |
| 阻塞率 | 阻塞数 / 总任务 | < 10% |
| 节点准时率 | 准时完成数 / 总完成数 | > 85% |
| 重复任务率 | 同类任务 / 总任务 | < 5% |

---

## 🎬 实际生产示例

### 4 人自媒体团队典型任务

```markdown
# 任务看板 - 2026-06-09

## 🔥 进行中
- [NODE-2-design] 调研报告封面图 | designer | 10:30 前
- [NODE-2-research] 小红书爆款规律 | researcher | 10:00 前

## ✅ 已完成（今日）
- [NODE-1] 派发任务 | manager | 09:15 ✓

## ⚠️ 阻塞
- 无

## 📅 待办
- [NODE-2-写作] 等待调研 | editor | 计划 10:30 启动
- [NODE-2-整合] 等待写作+设计 | coder | 计划 12:00
```

---

## 🔗 相关工具

- `scripts/assign-task.sh` — 派发任务到 Agent
- `scripts/update-task.sh` — 更新任务状态
- `scripts/notify-board.sh` — 同步看板到飞书
- `feishu_send_group.py` — 飞书群消息发送

详见 `shared/` 目录。

---

**最后更新**: 2026-06-09  
**文档版本**: v1.0  
**维护者**: Mac 协调者
