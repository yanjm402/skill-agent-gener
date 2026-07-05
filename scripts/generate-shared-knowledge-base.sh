#!/bin/bash
# generate-shared-knowledge-base.sh - Generate customized shared knowledge base
# Usage: ./generate-shared-knowledge-base.sh --team-config <config.json>

set -e

TEAM_CONFIG=""
SHARED_DIR="$HOME/.openclaw/shared"

while [[ $# -gt 0 ]]; do
    case $1 in
        --team-config) TEAM_CONFIG="$2"; shift 2 ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

if [[ -z "$TEAM_CONFIG" || ! -f "$TEAM_CONFIG" ]]; then
    echo "❌ Error: --team-config <config.json> is required"
    exit 1
fi

echo "╔══════════════════════════════════════════════════════════╗"
echo "║   Generating Shared Knowledge Base"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# Parse team configuration
TEAM_NAME=$(jq -r '.teamName' "$TEAM_CONFIG")
TEAM_TYPE=$(jq -r '.teamType' "$TEAM_CONFIG")
TEAM_SIZE=$(jq '.agents | length' "$TEAM_CONFIG")
WORK_MECHANISM=$(jq -r '.workMechanism' "$TEAM_CONFIG")

echo "📋 Team Configuration:"
echo "   Name: $TEAM_NAME"
echo "   Type: $TEAM_TYPE"
echo "   Size: $TEAM_SIZE agents"
echo "   Mechanism: $WORK_MECHANISM"
echo ""

# Step 1: Generate directory structure based on team type
echo "📁 Step 1/5: Generating directory structure..."

case $TEAM_TYPE in
    content)
        mkdir -p "$SHARED_DIR/notes/{research,drafts,final,style-guide}"
        echo "   ✅ Content team structure created"
        ;;
    development)
        mkdir -p "$SHARED_DIR/notes/{requirements,architecture,code,api,testing}"
        echo "   ✅ Development team structure created"
        ;;
    research)
        mkdir -p "$SHARED_DIR/notes/{projects,data,analysis,publications,sources}"
        echo "   ✅ Research team structure created"
        ;;
    customer-service)
        mkdir -p "$SHARED_DIR/notes/{faq,solutions,escalations,training}"
        echo "   ✅ Customer service team structure created"
        ;;
    marketing)
        mkdir -p "$SHARED_DIR/notes/{campaigns,content,analytics,channels,assets}"
        echo "   ✅ Marketing team structure created"
        ;;
    operations)
        mkdir -p "$SHARED_DIR/notes/{processes,monitoring,incidents,improvements}"
        echo "   ✅ Operations team structure created"
        ;;
    *)
        mkdir -p "$SHARED_DIR/notes/{research,drafts,code}"
        echo "   ✅ Default structure created"
        ;;
esac

# Step 2: Generate tasks.md based on workflow
echo "📊 Step 2/5: Generating tasks.md..."

python3 << PYTHON_EOF
import json

team_config = json.load(open("$TEAM_CONFIG"))
team_type = team_config['teamType']
work_mechanism = team_config['workMechanism']

content = "# 任务看板\n\n"

# Add sections based on workflow
if work_mechanism == 'sequential':
    content += "## ⏳ 待开始\n\n"
    content += "## ➡ 进行中\n\n"
    content += "## 🔍 审核中\n\n"
    content += "## ✅ 已完成\n\n"
else:
    content += "## ➡ 进行中\n\n"
    content += "## ✅ 已完成\n\n"
    content += "## ⏳ 待开始\n\n"

# Add team-specific sections
if team_type == 'development':
    content += "## 🐛 已知问题\n\n"
elif team_type == 'research':
    content += "## 📊 研究中\n\n"
elif team_type == 'customer-service':
    content += "## ⚠️ 紧急事件\n\n"

content += "\n---\n\n"
content += f"**最后更新**: $(date +%Y-%m-%d)\n"

with open("$SHARED_DIR/tasks.md", 'w', encoding='utf-8') as f:
    f.write(content)

print(f"   ✅ tasks.md generated for {team_type} team")
PYTHON_EOF

# Step 3: Generate board.md based on team type
echo "📋 Step 3/5: Generating board.md..."

python3 << PYTHON_EOF
import json

team_config = json.load(open("$TEAM_CONFIG"))
team_type = team_config['teamType']
team_name = team_config['teamName']

content = f"# {team_name} 公告栏\n\n"
content += "## 本周重点任务\n\n"

# Add team-specific sections
if team_type == 'development':
    content += "## 🚀 当前 Sprint\n\n"
    content += "## 📊 燃尽图\n\n"
elif team_type == 'content':
    content += "## 📅 编辑日历\n\n"
    content += "## ✍️ 待审稿件\n\n"
elif team_type == 'operations':
    content += "## 📈 系统状态\n\n"
    content += "## ⚠️ 事件通知\n\n"
elif team_type == 'marketing':
    content += "## 📊 活动表现\n\n"
    content += "## 📅 营销日历\n\n"

content += "## 重要通知\n\n"
content += f"- ✅ [$(date +%Y-%m-%d)] {team_name} 共享知识库已上线\n\n"
content += "---\n\n"
content += f"**最后更新**: $(date +%Y-%m-%d)\n"

with open("$SHARED_DIR/board.md", 'w', encoding='utf-8') as f:
    f.write(content)

print(f"   ✅ board.md generated for {team_type} team")
PYTHON_EOF

# Step 4: Generate templates
echo "📚 Step 4/5: Generating templates..."

case $TEAM_TYPE in
    content)
        cat > "$SHARED_DIR/notes/drafts/README.md" << 'EOF'
# 文章草稿

**版本控制**: v1 → v2 → v3 → final

## 草稿列表

| 版本 | 日期 | 作者 | 状态 |
|------|------|------|------|
| v1 | 2026-04-07 | editor | 初稿 |

## 审稿流程

1. 初稿 (v1)
2. 修改 (v2)
3. 定稿 (final)
4. 发布
EOF
        echo "   ✅ Content templates created"
        ;;
    development)
        cat > "$SHARED_DIR/notes/code/README.md" << 'EOF'
# 代码文档

## 项目列表

## 技术栈

## API 文档

## 代码审查清单

- [ ] 代码规范
- [ ] 单元测试
- [ ] 文档更新
- [ ] 性能测试
EOF
        echo "   ✅ Development templates created"
        ;;
    research)
        cat > "$SHARED_DIR/notes/analysis/README.md" << 'EOF'
# 分析报告

## 报告模板

### 执行摘要

### 方法论

### 核心发现

### 结论与建议

### 参考资料
EOF
        echo "   ✅ Research templates created"
        ;;
    *)
        cat > "$SHARED_DIR/notes/research/README.md" << 'EOF'
# 调研报告

**任务 ID**: TASK-XXX  
**负责人**:   
**日期**:   

---

## 执行摘要

## 核心发现

## 结论与建议
EOF
        echo "   ✅ Default templates created"
        ;;
esac

# Step 5: Configure agents
echo "⚙️  Step 5/5: Configuring agents..."

python3 << PYTHON_EOF
import json

team_config = json.load(open("$TEAM_CONFIG"))
agents = team_config['agents']

# Update each agent's config
for agent in agents:
    agent_id = agent['id']
    if agent_id == 'main':
        config_path = "$HOME/.openclaw/workspace/openclaw.json"
    else:
        config_path = f"$HOME/.openclaw/workspace_{agent_id}/openclaw.json"
    
    try:
        with open(config_path, 'r') as f:
            config = json.load(f)
        
        config['sharedDirectory'] = '/Users/your-username/.openclaw/shared'
        config['teamName'] = team_config['teamName']
        config['teamType'] = team_config['teamType']
        
        if 'tools' not in config:
            config['tools'] = {}
        
        config['tools']['fs'] = {
            'workspaceOnly': False,
            'allowPaths': ['/Users/your-username/.openclaw/shared']
        }
        
        # Enable A2A for all team members
        team_agent_ids = [a['id'] for a in agents]
        config['tools']['agentToAgent'] = {
            'enabled': True,
            'allow': team_agent_ids
        }
        
        config['tools']['sessions'] = {
            'visibility': 'all'
        }
        
        with open(config_path, 'w') as f:
            json.dump(config, f, indent=2)
        
        print(f"   ✅ Configured: workspace_{agent_id}")
    except Exception as e:
        print(f"   ⚠️  Could not configure {agent_id}: {e}")
PYTHON_EOF

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║     ✅ Shared Knowledge Base Generated!                  ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "📁 Location: $SHARED_DIR"
echo "📊 Task board: $SHARED_DIR/tasks.md"
echo "📢 Bulletin: $SHARED_DIR/board.md"
echo "📚 Notes: $SHARED_DIR/notes/"
echo ""
echo "🎯 Team Configuration:"
echo "   Name: $TEAM_NAME"
echo "   Type: $TEAM_TYPE"
echo "   Size: $TEAM_SIZE agents"
echo "   Mechanism: $WORK_MECHANISM"
echo ""
echo "🚀 Next Steps:"
echo ""
echo "   1. Review generated files:"
echo "      cat $SHARED_DIR/tasks.md"
echo "      cat $SHARED_DIR/board.md"
echo ""
echo "   2. Customize templates in notes/"
echo ""
echo "   3. Restart Gateway:"
echo "      openclaw gateway restart"
echo ""
echo "   4. Test collaboration workflow"
echo ""
