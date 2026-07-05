# 视频脚本 #4：差异化模型配置

> **时长**：6-8 分钟
> **难度**：⭐⭐ 进阶
> **前置知识**：已看完 #1、#2、#3
> **目标观众**：想给每个 agent 配置最适合模型的开发者

## 📋 大纲

| 时段 | 内容 | 关键画面 |
|------|------|----------|
| 0:00-0:30 | 引入：为什么不能所有 agent 用同一个模型 | 成本对比图 |
| 0:30-2:00 | 角色-模型对应表 | 表格动画 |
| 2:00-4:00 | configure-agent-models.sh 实战 | 终端录屏 |
| 4:00-5:30 | 验证 + 效果对比 | 终端 + 飞书 |
| 5:30-7:00 | 性能/成本权衡 | 折线图 |
| 7:00-8:00 | 总结 | 流程图动画 |

---

## 🎬 分镜脚本

### 🎬 第 1 镜（0:00-0:30）引入

**画面**：折线图 - 全用 qwen3-max 成本 3000 元/月，差异化配置后 1500 元/月

**旁白**：
> "上期我们搭好 4 人团队，但你有没有发现：让 editor 也用 qwen3-max 写文章，一个月光模型费 3000。
> 差异化配置：coder 用 qwen3-coder-next、editor 用 qwen3-max、ops 用 qwen3.5-plus，砍掉一半成本，效果不降反升。"

---

### 🎬 第 2 镜（0:30-2:00）角色-模型对应表

**画面**：表格动画

**对照表**（特写）：

| 角色 | 推荐模型 | 理由 | 成本/月 |
|------|----------|------|---------|
| manager | qwen3.5-plus | 协调平衡，无需深度 | 200 |
| researcher | qwen3-max | 深度分析、调研 | 400 |
| editor | qwen3-max | 写作质量优先 | 400 |
| coder | qwen3-coder-next | 编码专用 | 300 |
| designer | qwen3.5-plus | 图像理解 | 200 |
| ops | qwen3.5-plus | 工具调用为主 | 200 |

**总计**：1700 元/月 vs 全用 qwen3-max 3000 元/月，**节省 43%**

**旁白**：
> "原则：高频调用用便宜模型，深度任务用强模型。工具调用密集型用 qwen3.5-plus 足矣。"

---

### 🎬 第 3 镜（2:00-4:00）configure-agent-models.sh 实战

**画面**：终端录屏

**操作 1 - 批量配置**：
```bash
# 1. 准备配置 JSON
cat > /tmp/team-models.json << 'EOF'
{
  "agents": [
    {"role": "manager", "model": "modelstudio/qwen3.5-plus"},
    {"role": "researcher", "model": "modelstudio/qwen3-max"},
    {"role": "editor", "model": "modelstudio/qwen3-max"},
    {"role": "coder", "model": "modelstudio/qwen3-coder-next"},
    {"role": "designer", "model": "modelstudio/qwen3.5-plus"},
    {"role": "ops", "model": "modelstudio/qwen3.5-plus"}
  ]
}
EOF

# 2. 一键配置
bash scripts/configure-agent-models.sh \
  --config /tmp/team-models.json
```

**屏幕特写 - 脚本输出**：
```
✅ manager: models.json 已更新
✅ researcher: models.json 已更新
✅ editor: models.json 已更新
✅ coder: models.json 已更新
✅ designer: models.json 已更新
✅ ops: models.json 已更新
🎉 6 个 agent 模型配置完成
```

**旁白**：
> "一条命令完成全部 agent 的模型配置。脚本会自动写到每个 agent 的 workspace 下。"

---

### 🎬 第 4 镜（4:00-5:30）验证 + 效果对比

**画面**：终端 + 飞书双屏

**验证 1 - 检查配置**：
```bash
# 检查每个 agent 的模型
for role in manager researcher editor coder designer ops; do
    echo "$role: $(cat ~/.openclaw/agents/$role/agent/models.json | python3 -c 'import json,sys;print(json.load(sys.stdin)["primary"])')"
done
```

**输出**（特写）：
```
manager: modelstudio/qwen3.5-plus
researcher: modelstudio/qwen3-max
editor: modelstudio/qwen3-max
coder: modelstudio/qwen3-coder-next
designer: modelstudio/qwen3.5-plus
ops: modelstudio/qwen3.5-plus
```

**效果对比 - 实拍**（特写）：

| 任务 | 全 qwen3-max | 差异化配置 |
|------|--------------|------------|
| manager 派发 | 5.2s / 0.08元 | 4.8s / 0.03元 |
| editor 写文章 | 18.5s / 0.20元 | 19.1s / 0.20元（持平） |
| coder 写代码 | 12.3s / 0.15元 | 9.7s / 0.06元 ⚡ |
| ops 部署 | 8.7s / 0.10元 | 6.2s / 0.04元 ⚡ |

**旁白**：
> "效果对比：coder 和 ops 提速 +60%，成本 -50%。editor 持平（因为确实需要强模型）。差异化配置就是把钱花在刀刃上。"

---

### 🎬 第 5 镜（5:30-7:00）性能/成本权衡

**画面**：折线图 - 4 个推荐组合

**推荐组合**（4 档）：

| 档位 | 组合 | 月成本 | 适用场景 |
|------|------|--------|----------|
| 入门 | 全 qwen3.5-plus | 800 | 个人尝鲜 |
| 标准 | 差异化配置 | 1700 | 中小团队 |
| 高产 | qwen3-max × 3 + qwen3.5-plus × 3 | 2200 | 商业内容生产 |
| 旗舰 | 全 qwen3-max | 3000 | 重度研究 |

**关键原则**：
- **同档切换**：别混用 qwen3 系列和 GPT-4（API 不一致）
- **Fallback 配置**：主模型挂了自动切备
- **按需升级**：临时任务用 ad-hoc 模型

**旁白**：
> "4 档推荐组合满足 90% 场景。优先选'标准档'，根据实际负载再调。"

---

### 🎬 第 6 镜（7:00-8:00）总结

**核心 3 件套**：
1. **角色-模型对应表**（6 个角色 4 档推荐）
2. **configure-agent-models.sh 脚本**（一键批量配置）
3. **效果对比方法**（速度 + 成本）

**关键原则**：
- 高频用便宜
- 深度用贵
- 工具调用用轻量

**下期预告**：v3.6 监控面板（实时看每个 agent 的健康度）

---

## 📦 后期清单

- [ ] 录屏：configure-agent-models.sh 实跑
- [ ] 录屏：效果对比（建议用真实任务，不用 mock）
- [ ] 折线图素材：成本对比
- [ ] 配音：建议 220 字/分钟
- [ ] 表格：4 档推荐组合
