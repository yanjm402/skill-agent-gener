#!/bin/bash
# setup-shared-knowledge-base.sh - Setup shared knowledge base for multi-agent collaboration
# Usage: ./setup-shared-knowledge-base.sh

set -e

SHARED_DIR="$HOME/.openclaw/shared"
SCRIPTS_DIR="$SHARED_DIR/scripts"
OPENCLAW_DIR="$HOME/.openclaw"

echo "╔══════════════════════════════════════════════════════════╗"
echo "║     Setting Up Shared Knowledge Base"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# Step 1: Create directory structure
echo "📁 Step 1/5: Creating directory structure..."
mkdir -p "$SHARED_DIR/notes/{research,drafts,code}"
mkdir -p "$SHARED_DIR/scripts"
echo "   ✅ Created: $SHARED_DIR"
echo "   ✅ Created: $SHARED_DIR/notes/{research,drafts,code}"
echo ""

# Step 2: Create board.md
echo "📋 Step 2/5: Creating board.md..."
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
echo "   ✅ Created: $SHARED_DIR/board.md"
echo ""

# Step 3: Create tasks.md
echo "📊 Step 3/5: Creating tasks.md..."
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
echo "   ✅ Created: $SHARED_DIR/tasks.md"
echo ""

# Step 4: Create templates
echo "📚 Step 4/5: Creating templates..."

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

echo "   ✅ Created: notes/research/README.md"
echo "   ✅ Created: notes/drafts/README.md"
echo "   ✅ Created: notes/code/README.md"
echo ""

# Step 5: Update global config
echo "⚙️  Step 5/5: Updating global configuration..."

python3 << PYTHON_EOF
import json
import os

config_path = "$OPENCLAW_DIR/openclaw.json"

try:
    with open(config_path, 'r') as f:
        config = json.load(f)
    
    # Add memorySearch extraPaths
    if 'agents' not in config:
        config['agents'] = {}
    if 'defaults' not in config['agents']:
        config['agents']['defaults'] = {}
    if 'memorySearch' not in config['agents']['defaults']:
        config['agents']['defaults']['memorySearch'] = {}
    
    extra_paths = config['agents']['defaults']['memorySearch'].get('extraPaths', [])
    if '~/.openclaw/shared' not in extra_paths:
        extra_paths.append('~/.openclaw/shared')
        config['agents']['defaults']['memorySearch']['extraPaths'] = extra_paths
        print("   ✅ Added memorySearch extraPaths to global config")
    else:
        print("   ℹ️  memorySearch extraPaths already configured")
    
    with open(config_path, 'w') as f:
        json.dump(config, f, indent=2)
    
except Exception as e:
    print(f"   ⚠️  Could not update global config: {e}")
PYTHON_EOF

# Update agent workspace configs
for agent in main manager researcher editor coder; do
    if [ "$agent" = "main" ]; then
        config_file="$OPENCLAW_DIR/workspace/openclaw.json"
    else
        config_file="$OPENCLAW_DIR/workspace_${agent}/openclaw.json"
    fi
    
    if [ -f "$config_file" ]; then
        python3 << PYTHON_EOF
import json

config_path = "$config_file"

try:
    with open(config_path, 'r') as f:
        config = json.load(f)
    
    config['sharedDirectory'] = '/Users/your-username/.openclaw/shared'
    
    if 'tools' not in config:
        config['tools'] = {}
    
    if 'fs' not in config['tools']:
        config['tools']['fs'] = {}
    
    config['tools']['fs']['workspaceOnly'] = False
    if '/Users/your-username/.openclaw/shared' not in config['tools']['fs'].get('allowPaths', []):
        config['tools']['fs'].setdefault('allowPaths', []).append('/Users/your-username/.openclaw/shared')
    
    with open(config_path, 'w') as f:
        json.dump(config, f, indent=2)
    
    print(f"   ✅ Updated: workspace_${agent}/openclaw.json")
except Exception as e:
    print(f"   ⚠️  Could not update {config_path}: {e}")
PYTHON_EOF
    fi
done

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║          ✅ Shared Knowledge Base Ready!                 ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "📁 Location: $SHARED_DIR"
echo "📊 Task board: $SHARED_DIR/tasks.md"
echo "📢 Bulletin: $SHARED_DIR/board.md"
echo "📚 Notes: $SHARED_DIR/notes/"
echo ""
echo "🚀 Next Steps:"
echo ""
echo "   1. Review tasks.md and board.md"
echo "   2. Customize templates in notes/"
echo "   3. Test with demo workflow:"
echo "      cd $SCRIPTS_DIR"
echo "      ./demo-workflow.sh"
echo ""
echo "   4. See documentation:"
echo "      ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/references/shared-knowledge-base-setup.md"
echo ""
