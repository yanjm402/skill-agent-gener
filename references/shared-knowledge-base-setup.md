# Shared Knowledge Base Setup

**Version**: 2.0  
**Date**: 2026-04-07  
**Status**: ✅ Production Ready

---

## 🎯 Purpose

Enable automated multi-agent collaboration where:
- Boss gives one clear requirement
- Manager decomposes and assigns tasks
- Specialists work in parallel
- Results are automatically shared
- Progress is tracked in real-time

---

## 📁 Directory Structure

```
~/.openclaw/shared/
├── board.md           # Team bulletin board
├── tasks.md           # Task kanban board
└── notes/
    ├── research/      # Research reports
    ├── drafts/        # Article drafts
    └── code/          # Code documentation
```

---

## 🔧 Setup Script

```bash
#!/bin/bash
# setup-shared-knowledge-base.sh

set -e

SHARED_DIR="$HOME/.openclaw/shared"

echo "📁 Creating shared directory structure..."
mkdir -p "$SHARED_DIR/notes/{research,drafts,code}"

echo "📋 Creating board.md..."
cat > "$SHARED_DIR/board.md" << 'EOF'
# 团队公告栏

## 本周重点任务

- [2026-04-07] 调研员：AI Agent 技术调研 ✅ 已完成
- [2026-04-07] 写作员：技术博客撰写 ➡ 进行中
- [2026-04-08] 技术员：数据分析脚本开发 ⏳ 待开始

## 重要通知

- ✅ [2026-04-07] 共享知识库 2.0 上线
- ✅ [2026-04-07] Agent 间通信系统已上线

---

**最后更新**: 2026-04-07
EOF

echo "📊 Creating tasks.md..."
cat > "$SHARED_DIR/tasks.md" << 'EOF'
# 任务看板

## ➡ 进行中

- [2026-04-07] 编辑：《OpenClaw 实战指南》撰写 — 派发人：项目经理
  - 预计完成：2026-04-08
  - 依赖：调研员的调研报告

## ✅ 已完成

- [2026-04-07] 调研员：AI Agent 技术调研 — 派发人：项目经理
  - 完成时间：2026-04-07 18:30
  - 产出：shared/notes/research/ai-trends.md

## ⏳ 待开始

- [2026-04-08] 技术员：数据可视化脚本 — 派发人：项目经理

---

**最后更新**: 2026-04-07
EOF

echo "📚 Creating templates..."
mkdir -p "$SHARED_DIR/notes/{research,drafts,code}"

cat > "$SHARED_DIR/notes/research/README.md" << 'EOF'
# 调研报告

**任务 ID**: TASK-XXX  
**负责人**: researcher  
**日期**: 2026-04-07  

---

## 执行摘要

## 核心发现

## 结论与建议
EOF

cat > "$SHARED_DIR/notes/drafts/README.md" << 'EOF'
# 文章草稿

**任务 ID**: TASK-XXX  
**作者**: editor  
**版本**: v0.1  
**日期**: 2026-04-07  

---

## 标题

## 正文
EOF

cat > "$SHARED_DIR/notes/code/README.md" << 'EOF'
# 代码文档

**任务 ID**: TASK-XXX  
**开发者**: coder  
**日期**: 2026-04-07  

---

## 项目说明

## 技术栈

## 使用说明
EOF

echo "🛠️ Creating helper scripts..."

# assign-task.sh
cat > "$SHARED_DIR/scripts/assign-task.sh" << 'SCRIPT'
#!/bin/bash
# assign-task.sh - Assign task and update kanban
set -e

TASK_ID=""
TITLE=""
ASSIGN_TO=""
ASSIGN_FROM="项目经理"
DUE_DATE=""
DEPENDS=""
TASKS_FILE="$HOME/.openclaw/shared/tasks.md"

while [[ $# -gt 0 ]]; do
    case $1 in
        --id) TASK_ID="$2"; shift 2 ;;
        --title) TITLE="$2"; shift 2 ;;
        --to) ASSIGN_TO="$2"; shift 2 ;;
        --from) ASSIGN_FROM="$2"; shift 2 ;;
        --due) DUE_DATE="$2"; shift 2 ;;
        --depends) DEPENDS="$2"; shift 2 ;;
        *) echo "Unknown: $1"; exit 1 ;;
    esac
done

if [[ -z "$TASK_ID" || -z "$TITLE" || -z "$ASSIGN_TO" ]]; then
    echo "❌ Error: --id, --title, --to required"
    exit 1
fi

TIMESTAMP=$(date +%Y-%m-%d)

# Map agent to Chinese role
case $ASSIGN_TO in
    researcher) ROLE="调研员" ;;
    editor) ROLE="编辑" ;;
    coder) ROLE="技术员" ;;
    *) ROLE="$ASSIGN_TO" ;;
esac

python3 << PYTHON
import re

task_entry = f"""
- [{timestamp}] {role}: {title} — 派发人：{assign_from}"""

if due_date:
    task_entry += f"""
  - 预计完成：{due_date}"""

if depends:
    task_entry += f"""
  - 依赖：{depends}"""

with open(tasks_file, 'r', encoding='utf-8') as f:
    content = f.read()

lines = content.split('\\n')
new_lines = []
inserted = False

for line in lines:
    new_lines.append(line)
    if line.strip() == '## ⏳ 待开始' and not inserted:
        new_lines.append(task_entry.strip())
        inserted = True

if not inserted:
    new_lines.append('')
    new_lines.append('## ⏳ 待开始')
    new_lines.append(task_entry.strip())

content = '\\n'.join(new_lines)
content = re.sub(r'\\*\\*最后更新\\*\\*: [^\\n]+', f'**最后更新**: {timestamp}', content)

with open(tasks_file, 'w', encoding='utf-8') as f:
    f.write(content)

print(f"✅ Task {task_id} assigned")
PYTHON

echo "✅ Shared knowledge base setup complete!"
echo ""
echo "📁 Location: $SHARED_DIR"
echo "📊 Task board: $SHARED_DIR/tasks.md"
echo "📢 Bulletin: $SHARED_DIR/board.md"
echo "📚 Notes: $SHARED_DIR/notes/"
```

---

## 🔐 Configuration

Add to global `openclaw.json`:

```json
{
  "agents": {
    "defaults": {
      "memorySearch": {
        "extraPaths": ["~/.openclaw/shared"]
      }
    }
  }
}
```

Update each agent's workspace config:

```json
{
  "sharedDirectory": "/Users/your-username/.openclaw/shared",
  "tools": {
    "fs": {
      "workspaceOnly": false,
      "allowPaths": ["/Users/your-username/.openclaw/shared"]
    },
    "agentToAgent": {
      "enabled": true,
      "allow": ["main", "manager", "researcher", "editor", "coder"]
    },
    "sessions": {
      "visibility": "all"
    }
  }
}
```

---

## 🤖 Agent Workflows

### Manager (Project Manager)

**Responsibilities**: Task decomposition, assignment, coordination, reporting

**Workflow**:
```
1. Receive boss requirement
2. Decompose into tasks
3. Assign via assign-task.sh
4. Update tasks.md
5. Monitor progress
6. Coordinate dependencies
7. Report to boss
```

**Commands**:
```bash
./assign-task.sh --id TASK-001 --title "AI 市场调研" --to researcher --due 2026-04-08
./notify-board.sh --from manager --message "新项目启动"
./update-task.sh --id TASK-001 --status done
```

---

### Researcher (Researcher)

**Responsibilities**: Information research, data analysis, report writing

**Workflow**:
```
1. Receive task
2. Execute research
3. Save to shared/notes/research/
4. Update tasks.md
5. Notify Manager
```

**Example**:
```python
memory_search(query="AI 市场")
write(path="shared/notes/research/ai-trends.md")
./update-task.sh --id TASK-001 --status done --output "notes/research/ai-trends.md"
```

---

### Editor (Writer)

**Responsibilities**: Content writing, article editing

**Workflow**:
```
1. Receive task
2. Search shared/notes/ for materials
3. Write draft
4. Save to shared/notes/drafts/
5. Update tasks.md
6. Notify Manager
```

**Example**:
```python
results = memory_search(query="AI 趋势")
report = read(path="shared/notes/research/ai-trends.md")
write(path="shared/notes/drafts/article-v1.md")
```

---

### Coder (Developer)

**Responsibilities**: Technical development, code implementation

**Workflow**:
```
1. Receive task
2. Search technical docs
3. Develop
4. Save to shared/notes/code/
5. Update tasks.md
6. Notify Manager
```

**Example**:
```python
memory_search(query="API 开发")
write(path="shared/notes/code/api-docs.md")
```

---

## 🔄 Complete Workflow Example

**Boss**: "写一篇 AI 市场分析文章"

```
1. Manager decomposes:
   - TASK-001: Research (researcher)
   - TASK-002: Writing (editor)
   - TASK-003: Visualization (coder)

2. Manager assigns:
   ./assign-task.sh --id TASK-001 --to researcher

3. Researcher executes:
   - Research
   - Save: shared/notes/research/ai-trends.md
   - Update: ./update-task.sh --id TASK-001 --status done

4. Manager coordinates:
   - Notify editor: "TASK-001 done, start TASK-002"

5. Editor writes:
   - Read research report
   - Write: shared/notes/drafts/article-v1.md
   - Update: ./update-task.sh --id TASK-002 --status done

6. Manager reports:
   "Boss, article completed!"
```

---

## 📊 Task Board Format

```markdown
# 任务看板

## ➡ 进行中

- [2026-04-07] 编辑：《OpenClaw 实战指南》撰写 — 派发人：项目经理
  - 预计完成：2026-04-08
  - 依赖：调研员的调研报告

## ✅ 已完成

- [2026-04-07] 调研员：AI Agent 技术调研 — 派发人：项目经理
  - 完成时间：2026-04-07 18:30
  - 产出：shared/notes/research/ai-trends.md

## ⏳ 待开始

- [2026-04-08] 技术员：数据可视化脚本 — 派发人：项目经理
```

---

## ✅ Setup Checklist

- [ ] Create directory structure
- [ ] Create board.md and tasks.md
- [ ] Create templates in notes/
- [ ] Create helper scripts
- [ ] Update global openclaw.json (memorySearch)
- [ ] Update each agent's config
- [ ] Test with demo workflow

---

## 🎓 Best Practices

1. **Update immediately** - Status changes update tasks.md immediately
2. **Standard naming** - Include task ID in filenames
3. **Communicate proactively** - Contact Manager when blocked
4. **Search first** - Check shared/notes/ before starting
5. **Share results** - Save all outputs to shared/notes/

---

## 📚 Related Documents

- Agent Guide: `shared/AGENT-GUIDE.md`
- Automation Manifesto: `shared/AUTOMATION-MANIFESTO.md`
- Deployment Summary: `shared/DEPLOYMENT-SUMMARY.md`

---

**Version**: 2.0 | **Updated**: 2026-04-07
