# Industry Templates for Agent Teams

**Version**: 1.0  
**Date**: 2026-04-07  
**Purpose**: Pre-configured templates for different industry scenarios

---

## 🎯 Purpose

Provide ready-to-use templates for common industry scenarios, enabling users to quickly deploy specialized Agent teams for their specific business needs.

---

## 📚 Template Categories

### 1. Education (教育领域)

#### 1.1 Course Development Team (课程开发团队)

**Team Configuration**:
```json
{
  "teamName": "Course Development Team",
  "teamType": "education-course",
  "industry": "education",
  "workMechanism": "sequential",
  "agents": [
    {
      "id": "manager",
      "role": "教学总监",
      "responsibilities": ["curriculum_planning", "quality_control", "coordination"]
    },
    {
      "id": "researcher",
      "role": "课程调研员",
      "responsibilities": ["market_research", "competitor_analysis", "learner_needs"]
    },
    {
      "id": "instructional_designer",
      "role": "教学设计师",
      "responsibilities": ["instructional_design", "learning_objectives", "assessment"]
    },
    {
      "id": "content_writer",
      "role": "内容撰写员",
      "responsibilities": ["content_creation", "script_writing", "exercises"]
    },
    {
      "id": "multimedia",
      "role": "多媒体制作",
      "responsibilities": ["video_production", "graphics", "interactive_elements"]
    },
    {
      "id": "reviewer",
      "role": "质量审核员",
      "responsibilities": ["quality_review", "accuracy_check", "compliance"]
    }
  ],
  "customSections": {
    "board": ["课程日历", "审核进度", "发布计划"],
    "tasks": ["课程开发中", "审核中", "已发布"],
    "notes": ["curriculum", "scripts", "multimedia", "assessments", "feedback"]
  }
}
```

**Generated Structure**:
```
shared/
├── board.md              # 课程开发进度
├── tasks.md              # 课程任务看板
└── notes/
    ├── curriculum/       # 课程大纲
    ├── scripts/          # 讲师脚本
    ├── multimedia/       # 视频/音频
    ├── assessments/      # 测验/作业
    └── feedback/         # 学员反馈
```

**Key Features**:
- Course development workflow
- Instructional design templates
- Quality review checklist
- Student feedback integration

---

#### 1.2 Student Support Team (学生支持团队)

**Team Configuration**:
```json
{
  "teamName": "Student Support Team",
  "teamType": "education-support",
  "industry": "education",
  "workMechanism": "parallel",
  "agents": [
    {"id": "manager", "role": "支持主管"},
    {"id": "advisor", "role": "学习顾问", "responsibilities": ["academic_advising", "progress_tracking"]},
    {"id": "tutor", "role": "辅导老师", "responsibilities": ["tutoring", "qna", "homework_help"]},
    {"id": "counselor", "role": "心理咨询师", "responsibilities": ["counseling", "motivation"]}
  ]
}
```

---

### 2. E-commerce (电商领域)

#### 2.1 Marketing & Promotion Team (营销推广团队)

**Team Configuration**:
```json
{
  "teamName": "E-commerce Marketing Team",
  "teamType": "ecommerce-marketing",
  "industry": "ecommerce",
  "workMechanism": "hybrid",
  "agents": [
    {
      "id": "manager",
      "role": "营销总监",
      "responsibilities": ["strategy", "budget", "coordination"]
    },
    {
      "id": "researcher",
      "role": "市场调研员",
      "responsibilities": ["market_trends", "competitor_analysis", "customer_insights"]
    },
    {
      "id": "content_creator",
      "role": "内容创作",
      "responsibilities": ["copywriting", "product_descriptions", "blog_posts"]
    },
    {
      "id": "social_media",
      "role": "社交媒体运营",
      "responsibilities": ["social_posts", "community_management", "influencer_outreach"]
    },
    {
      "id": "ads_specialist",
      "role": "广告投放",
      "responsibilities": ["ad_campaigns", "ppc_management", "roi_optimization"]
    },
    {
      "id": "analyst",
      "role": "数据分析师",
      "responsibilities": ["performance_tracking", "reporting", "insights"]
    }
  ],
  "customSections": {
    "board": ["营销活动日历", "促销计划", "KPI 看板"],
    "tasks": ["活动策划", "执行中", "效果分析"],
    "notes": ["campaigns", "content", "ads", "analytics", "competitors"]
  }
}
```

**Generated Structure**:
```
shared/
├── board.md              # 营销活动看板
├── tasks.md              # 营销任务
└── notes/
    ├── campaigns/        # 营销活动
    ├── content/          # 营销内容
    ├── ads/              # 广告素材
    ├── analytics/        # 数据表现
    └── competitors/      # 竞品分析
```

**Key Features**:
- Campaign planning templates
- ROI tracking
- A/B testing workflows
- Social media calendar

---

#### 2.2 Customer Service Team (客服团队)

**Team Configuration**:
```json
{
  "teamName": "E-commerce Customer Service",
  "teamType": "customer-service",
  "industry": "ecommerce",
  "workMechanism": "parallel",
  "agents": [
    {"id": "manager", "role": "客服主管"},
    {"id": "support_agent", "role": "客服专员", "responsibilities": ["inquiries", "complaints", "returns"]},
    {"id": "technical_support", "role": "技术支持", "responsibilities": ["technical_issues", "product_guidance"]},
    {"id": "vip_specialist", "role": "VIP 客服", "responsibilities": ["vip_service", "retention"]}
  ]
}
```

---

### 3. Healthcare (医疗健康)

#### 3.1 Health Content Team (健康内容团队)

**Team Configuration**:
```json
{
  "teamName": "Health Content Team",
  "teamType": "healthcare-content",
  "industry": "healthcare",
  "workMechanism": "sequential",
  "agents": [
    {"id": "manager", "role": "内容总监"},
    {"id": "medical_researcher", "role": "医学调研员", "responsibilities": ["literature_review", "evidence_gathering"]},
    {"id": "medical_writer", "role": "医学撰稿人", "responsibilities": ["content_creation", "accuracy"]},
    {"id": "medical_reviewer", "role": "医学审核", "responsibilities": ["medical_accuracy", "compliance"]},
    {"id": "editor", "role": "编辑", "responsibilities": ["editing", "publishing"]}
  ],
  "customSections": {
    "board": ["内容日历", "审核进度"],
    "tasks": ["撰写中", "医学审核", "已发布"],
    "notes": ["research", "drafts", "reviews", "published", "references"]
  }
}
```

**Key Features**:
- Medical accuracy verification
- Compliance checking
- Reference management
- Evidence-based content

---

### 4. Finance (金融领域)

#### 4.1 Investment Research Team (投资研究团队)

**Team Configuration**:
```json
{
  "teamName": "Investment Research Team",
  "teamType": "finance-research",
  "industry": "finance",
  "workMechanism": "sequential",
  "agents": [
    {"id": "manager", "role": "研究总监"},
    {"id": "analyst", "role": "行业分析师", "responsibilities": ["industry_analysis", "company_research"]},
    {"id": "quant", "role": "量化分析师", "responsibilities": ["financial_modeling", "valuation"]},
    {"id": "writer", "role": "报告撰写", "responsibilities": ["report_writing", "presentation"]},
    {"id": "compliance", "role": "合规审核", "responsibilities": ["compliance_review", "risk_assessment"]}
  ]
}
```

---

### 5. Legal (法律领域)

#### 5.1 Legal Research Team (法律研究团队)

**Team Configuration**:
```json
{
  "teamName": "Legal Research Team",
  "teamType": "legal-research",
  "industry": "legal",
  "workMechanism": "sequential",
  "agents": [
    {"id": "manager", "role": "合伙人律师"},
    {"id": "senior_associate", "role": "高年级律师", "responsibilities": ["legal_analysis", "strategy"]},
    {"id": "junior_associate", "role": "低年级律师", "responsibilities": ["case_research", "drafting"]},
    {"id": "paralegal", "role": "律师助理", "responsibilities": ["document_management", "filing"]}
  ]
}
```

---

### 6. Media & Entertainment (媒体娱乐)

#### 6.1 Content Production Team (内容制作团队)

**Team Configuration**:
```json
{
  "teamName": "Content Production Team",
  "teamType": "media-production",
  "industry": "media",
  "workMechanism": "hybrid",
  "agents": [
    {"id": "manager", "role": "制片人"},
    {"id": "writer", "role": "编剧", "responsibilities": ["scriptwriting", "storyline"]},
    {"id": "director", "role": "导演", "responsibilities": ["creative_direction", "production"]},
    {"id": "editor", "role": "剪辑师", "responsibilities": ["video_editing", "post_production"]},
    {"id": "marketing", "role": "营销", "responsibilities": ["promotion", "distribution"]}
  ]
}
```

---

### 7. Real Estate (房地产)

#### 7.1 Property Marketing Team (房产营销团队)

**Team Configuration**:
```json
{
  "teamName": "Property Marketing Team",
  "teamType": "realestate-marketing",
  "industry": "realestate",
  "workMechanism": "sequential",
  "agents": [
    {"id": "manager", "role": "营销经理"},
    {"id": "listing_agent", "role": "房源专员", "responsibilities": ["property_research", "listing_creation"]},
    {"id": "content_creator", "role": "内容创作", "responsibilities": ["descriptions", "brochures"]},
    {"id": "photographer", "role": "摄影/视频", "responsibilities": ["property_photos", "virtual_tours"]},
    {"id": "marketing", "role": "推广", "responsibilities": ["advertising", "open_houses"]}
  ]
}
```

---

### 8. Technology (科技行业)

#### 8.1 Product Launch Team (产品发布团队)

**Team Configuration**:
```json
{
  "teamName": "Product Launch Team",
  "teamType": "tech-launch",
  "industry": "technology",
  "workMechanism": "hybrid",
  "agents": [
    {"id": "manager", "role": "产品总监"},
    {"id": "pm", "role": "产品经理", "responsibilities": ["product_strategy", "roadmap"]},
    {"id": "engineer", "role": "技术负责人", "responsibilities": ["technical_implementation", "qa"]},
    {"id": "documentation", "role": "技术文档", "responsibilities": ["docs", "api_guides"]},
    {"id": "marketing", "role": "产品营销", "responsibilities": ["launch_campaign", "positioning"]},
    {"id": "support", "role": "客户支持", "responsibilities": ["training", "support_materials"]}
  ]
}
```

---

## 🔧 Template Usage

### Quick Start

```bash
# 1. Select template based on industry
cp ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/references/industry-templates/education-course.json ./team-config.json

# 2. Customize for your needs
# Edit team-config.json to adjust agents, responsibilities, etc.

# 3. Generate team
batch-create.sh --config team-config.json

# 4. Generate shared knowledge base
generate-shared-knowledge-base.sh --team-config team-config.json
```

### Customization Guide

1. **Adjust team size**: Add/remove agents based on workload
2. **Modify responsibilities**: Tailor to specific business needs
3. **Customize sections**: Add industry-specific board/tasks sections
4. **Extend workflows**: Adapt work mechanism to your process

---

## 📊 Template Matrix

| Industry | Template | Agents | Workflow | Complexity |
|----------|----------|--------|----------|------------|
| Education | Course Development | 6 | Sequential | Medium |
| Education | Student Support | 4 | Parallel | Simple |
| E-commerce | Marketing | 6 | Hybrid | Complex |
| E-commerce | Customer Service | 4 | Parallel | Simple |
| Healthcare | Content | 5 | Sequential | Complex |
| Finance | Investment Research | 5 | Sequential | Complex |
| Legal | Legal Research | 4 | Sequential | Medium |
| Media | Content Production | 5 | Hybrid | Complex |
| Real Estate | Property Marketing | 5 | Sequential | Medium |
| Technology | Product Launch | 6 | Hybrid | Complex |

---

## 🎓 Best Practices

### Template Selection

1. **Start with industry template** - Don't build from scratch
2. **Review agent roles** - Ensure they match your needs
3. **Adjust team size** - Scale based on workload
4. **Customize workflows** - Adapt to your process
5. **Test before deployment** - Run demo workflow first

### Template Creation

1. **Document responsibilities** - Clear role definitions
2. **Define workflows** - Map out handoff points
3. **Identify key artifacts** - What gets created/shared
4. **Plan coordination** - How team stays aligned
5. **Build in quality** - Review/approval steps

---

## 🚀 Extending Templates

### Adding New Industry

1. Create industry directory: `industry-templates/<industry>/`
2. Define team templates with unique `teamType`
3. Update generator to recognize new type
4. Add templates to documentation
5. Test with sample deployment

### Template Versioning

```json
{
  "_version": "1.0",
  "_updated": "2026-04-07",
  "_author": "Your Name",
  "_industry": "education"
}
```

---

## 📚 Related Documents

- `shared-knowledge-base-generator.md` - Generation logic
- `team-config-example.json` - Basic example
- `SKILL.md` - Main skill documentation

---

**Version**: 1.0 | **Updated**: 2026-04-07
