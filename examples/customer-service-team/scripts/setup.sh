#!/bin/bash
# 客服团队一键部署
set -e
TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cp "$TEMPLATE_DIR/configs/openclaw.json" "$HOME/.openclaw/openclaw.json"
for role in support kb escalation; do
    mkdir -p "$HOME/.openclaw/workspace_$role/agent"
    echo "{\"primary\":\"modelstudio/qwen3.5-plus\"}" > "$HOME/.openclaw/workspace_$role/agent/models.json"
done
mkdir -p "$HOME/.openclaw/shared/notes/kb"
echo "✅ 客服团队部署完成。编辑 openclaw.json 替换占位符后 openclaw gateway restart"
