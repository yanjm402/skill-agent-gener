#!/bin/bash
# 4 人自媒体团队一键部署脚本
# 用法：bash setup.sh

set -e

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "=== 4 人自媒体团队一键部署 ==="
echo ""

# 1. 复制配置模板
echo "[1/5] 复制配置模板..."
if [ -f "$HOME/.openclaw/openclaw.json" ]; then
    echo "  ⚠ ~/.openclaw/openclaw.json 已存在，备份为 openclaw.json.bak"
    cp "$HOME/.openclaw/openclaw.json" "$HOME/.openclaw/openclaw.json.bak.$(date +%Y%m%d_%H%M%S)"
fi
cp "$TEMPLATE_DIR/configs/openclaw.json" "$HOME/.openclaw/openclaw.json"
echo "  ✓ 配置文件已复制"

# 2. 创建共享知识库
echo "[2/5] 创建共享知识库..."
mkdir -p "$HOME/.openclaw/shared/notes"/{research,drafts,code,output,reports}
[ -f "$HOME/.openclaw/shared/tasks.md" ] || echo "# 任务看板" > "$HOME/.openclaw/shared/tasks.md"
[ -f "$HOME/.openclaw/shared/board.md" ] || echo "# 团队公告" > "$HOME/.openclaw/shared/board.md"
echo "  ✓ 共享知识库已创建"

# 3. 部署飞书群发脚本
echo "[3/5] 部署飞书群发脚本..."
mkdir -p "$HOME/.openclaw/shared/scripts"
if [ -f "$SKILL_DIR/references/../../shared/scripts/feishu_send_group.py" ]; then
    cp "$HOME/.openclaw/shared/scripts/feishu_send_group.py" "$HOME/.openclaw/shared/scripts/" 2>/dev/null || true
    echo "  ✓ 飞书群发脚本已部署"
else
    echo "  ⚠ 飞书群发脚本需手动部署（参考生产经验文档）"
fi

# 4. 配置 agent 工作区
echo "[4/5] 创建 agent 工作区..."
for role in manager researcher editor; do
    if [ ! -d "$HOME/.openclaw/workspace_$role" ]; then
        mkdir -p "$HOME/.openclaw/workspace_$role/agent"
        echo "{\"primary\":\"modelstudio/qwen3.5-plus\"}" > "$HOME/.openclaw/workspace_$role/agent/models.json"
        echo "  ✓ workspace_$role 已创建"
    fi
done

# 5. 验证
echo "[5/5] 验证配置..."
bash "$SKILL_DIR/scripts/validate-config.sh" --all 2>&1 | tail -5 || true

echo ""
echo "=== 部署完成 ==="
echo ""
echo "下一步："
echo "  1. 编辑 ~/.openclaw/openclaw.json，替换所有 REPLACE_WITH_REAL_SECRET"
echo "  2. 编辑 ~/.openclaw/openclaw.json，替换所有 oc_xxxxx_* 群组 ID"
echo "  3. openclaw gateway restart"
echo "  4. 在飞书群中测试消息路由"
echo ""
echo "详细文档：cat $TEMPLATE_DIR/README.md"
