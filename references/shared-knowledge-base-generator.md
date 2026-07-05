# Shared Knowledge Base Generator

**Version**: 1.0  
**Date**: 2026-04-07  
**Purpose**: Generate customized shared knowledge base based on agent team configuration

---

## 🎯 Objective

Generate a tailored shared knowledge base that matches:
- Agent team type (e.g., content team, dev team, research team)
- Team size (2-20+ agents)
- Work mechanisms (sequential, parallel, hybrid)
- Role definitions and responsibilities

---

## 📋 Input Parameters

### Team Configuration

```json
{
  "teamName": "Content Creation Team",
  "teamType": "content",
  "agents": [
    {
      "id": "manager",
      "role": "Project Manager",
      "roleCN": "项目经理",
      "responsibilities": ["task_decomposition", "coordination", "reporting"]
    },
    {
      "id": "researcher",
      "role": "Researcher",
      "roleCN": "调研员",
      "responsibilities": ["information_research", "data_analysis", "report_writing"]
    },
    {
      "id": "editor",
      "role": "Content Editor",
      "roleCN": "编辑",
      "responsibilities": ["content_writing", "editing", "publishing"]
    },
    {
      "id": "coder",
      "role": "Developer",
      "roleCN": "技术员",
      "responsibilities": ["technical_development", "automation", "documentation"]
    }
  ],
  "workMechanism": "hybrid",
  "collaborationPatterns": {
    "taskFlow": "sequential_with_parallel",
    "informationSharing": "shared_directory",
    "progressTracking": "kanban_board",
    "coordination": "manager_centralized"
  }
}
```

---

## 🏗️ Team Types and Templates

### 1. Content Creation Team (内容创作团队)

**Characteristics**:
- Sequential workflow: Research → Write → Edit → Publish
- Heavy document sharing
- Version control important

**Generated Structure**:
```
shared/
├── board.md
├── tasks.md
└── notes/
    ├── research/        # Research reports
    ├── drafts/          # Article drafts (v1, v2, v3...)
    ├── final/           # Published content
    └── style-guide/     # Writing guidelines
```

**Key Features**:
- Draft versioning template
- Style guide section
- Editorial calendar in board.md
- Review workflow in tasks.md

---

### 2. Development Team (技术开发团队)

**Characteristics**:
- Parallel development streams
- Code review process
- Technical documentation
- Sprint-based workflow

**Generated Structure**:
```
shared/
├── board.md              # Sprint goals
├── tasks.md              # User stories + tasks
└── notes/
    ├── requirements/     # PRDs, specs
    ├── architecture/     # Design docs
    ├── code/            # Code documentation
    ├── api/             # API documentation
    └── testing/         # Test plans, reports
```

**Key Features**:
- Sprint planning template
- Code review checklist
- API documentation template
- Bug tracking in tasks.md

---

### 3. Research Team (调研分析团队)

**Characteristics**:
- Deep research focus
- Data analysis heavy
- Report generation
- Source citation important

**Generated Structure**:
```
shared/
├── board.md              # Research priorities
├── tasks.md              # Research projects
└── notes/
    ├── projects/         # By research project
    ├── data/            # Raw data, datasets
    ├── analysis/        # Analysis reports
    ├── publications/    # Published papers
    └── sources/         # Reference materials
```

**Key Features**:
- Research methodology templates
- Citation format guidelines
- Data analysis templates
- Publication workflow

---

### 4. Customer Service Team (客服团队)

**Characteristics**:
- High-frequency interactions
- Quick response needed
- Knowledge base critical
- Escalation workflows

**Generated Structure**:
```
shared/
├── board.md              # Announcements, updates
├── tasks.md              # Escalated issues
└── notes/
    ├── faq/             # Frequently asked questions
    ├── solutions/       # Known solutions
    ├── escalations/     # Escalated cases
    └── training/        # Training materials
```

**Key Features**:
- FAQ template
- Escalation workflow
- Response time SLA tracking
- Knowledge base search optimization

---

### 5. Marketing Team (市场营销团队)

**Characteristics**:
- Campaign-based work
- Multi-channel coordination
- Analytics focused
- Creative collaboration

**Generated Structure**:
```
shared/
├── board.md              # Campaign announcements
├── tasks.md              # Campaign tasks
└── notes/
    ├── campaigns/        # By campaign
    ├── content/          # Marketing content
    ├── analytics/        # Performance data
    ├── channels/         # Channel-specific
    └── assets/           # Brand assets
```

**Key Features**:
- Campaign planning template
- Content calendar
- Analytics dashboard links
- Brand guidelines

---

### 6. Operations Team (运营团队)

**Characteristics**:
- Process-driven
- Monitoring focused
- Incident response
- Continuous improvement

**Generated Structure**:
```
shared/
├── board.md              # Operational status
├── tasks.md              # Incidents, improvements
└── notes/
    ├── processes/        # SOPs
    ├── monitoring/       # Dashboards, alerts
    ├── incidents/        # Incident reports
    └── improvements/     # Optimization proposals
```

**Key Features**:
- SOP templates
- Incident response workflow
- Monitoring dashboard links
- Improvement tracking

---

## 🔧 Generation Logic

### Based on Team Size

| Size | Configuration |
|------|---------------|
| 2-3 agents | Simplified structure, direct communication |
| 4-6 agents | Standard structure, manager coordination |
| 7-10 agents | Hierarchical structure, sub-teams |
| 10+ agents | Complex structure, multiple managers |

### Based on Work Mechanism

**Sequential** (线性流程):
- Clear handoff points
- Dependency tracking
- Stage-gate reviews

**Parallel** (并行协作):
- Shared resource pool
- Conflict resolution
- Synchronization points

**Hybrid** (混合模式):
- Sequential phases with parallel sub-tasks
- Flexible coordination
- Adaptive workflows

---

## 📝 Dynamic Configuration

### tasks.md Template Generation

```python
def generate_tasks_md(team_config):
    content = "# 任务看板\n\n"
    
    # Add sections based on workflow
    if team_config['workMechanism'] == 'sequential':
        content += "## ⏳ 待开始\n\n"
        content += "## ➡ 进行中\n\n"
        content += "## 🔍 审核中\n\n"  # Added review stage
        content += "## ✅ 已完成\n\n"
    else:
        content += "## ➡ 进行中\n\n"
        content += "## ✅ 已完成\n\n"
        content += "## ⏳ 待开始\n\n"
    
    # Add custom fields based on team type
    if team_config['teamType'] == 'development':
        content += "## 🐛 已知问题\n\n"
    elif team_config['teamType'] == 'research':
        content += "## 📊 研究中\n\n"
    
    return content
```

### board.md Template Generation

```python
def generate_board_md(team_config):
    content = "# 团队公告栏\n\n"
    content += "## 本周重点任务\n\n"
    
    # Add team-specific sections
    if team_config['teamType'] == 'development':
        content += "## 🚀 当前 Sprint\n\n"
        content += "## 📊 燃尽图\n\n"
    elif team_config['teamType'] == 'content':
        content += "## 📅 编辑日历\n\n"
        content += "## ✍️ 待审稿件\n\n"
    elif team_config['teamType'] == 'operations':
        content += "## 📈 系统状态\n\n"
        content += "## ⚠️ 事件通知\n\n"
    
    content += "## 重要通知\n\n"
    return content
```

---

## 🛠️ Implementation

### Generator Script Structure

```bash
#!/bin/bash
# generate-shared-knowledge-base.sh

# Input: team-config.json
# Output: Customized shared/ directory

TEAM_CONFIG="$1"

# Parse team configuration
TEAM_TYPE=$(jq -r '.teamType' "$TEAM_CONFIG")
TEAM_SIZE=$(jq '.agents | length' "$TEAM_CONFIG")
WORK_MECHANISM=$(jq -r '.workMechanism' "$TEAM_CONFIG")

# Generate structure based on team type
generate_structure "$TEAM_TYPE"

# Generate templates based on team size
generate_templates "$TEAM_SIZE"

# Configure workflows based on mechanism
configure_workflows "$WORK_MECHANISM"

# Update agent configurations
update_agent_configs "$TEAM_CONFIG"
```

---

## ✅ Validation Checklist

After generation, verify:

- [ ] Directory structure matches team type
- [ ] Templates are relevant to team work
- [ ] Task board reflects workflow
- [ ] Bulletin board has appropriate sections
- [ ] All agents have correct access
- [ ] memorySearch configured correctly
- [ ] A2A communication enabled
- [ ] Demo workflow tested

---

## 🎓 Best Practices

1. **Start with template** - Use team type as base
2. **Customize for team** - Adjust based on specific needs
3. **Keep it simple** - Don't over-engineer initially
4. **Iterate and improve** - Evolve based on usage
5. **Document decisions** - Record why certain choices made

---

## 📚 Examples

### Example 1: 4-Agent Content Team

```json
{
  "teamName": "Content Team",
  "teamType": "content",
  "agents": ["manager", "researcher", "editor", "coder"],
  "workMechanism": "sequential"
}
```

**Generated**:
- Standard structure with research/drafts/final
- Editorial calendar in board.md
- Version control in drafts/
- Review workflow in tasks.md

### Example 2: 6-Agent Dev Team

```json
{
  "teamName": "Platform Team",
  "teamType": "development",
  "agents": ["manager", "architect", "backend1", "backend2", "frontend", "qa"],
  "workMechanism": "parallel"
}
```

**Generated**:
- Sprint-based structure
- Parallel development streams
- Code review workflow
- QA integration

---

**Version**: 1.0 | **Updated**: 2026-04-07
