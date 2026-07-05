#!/bin/bash
# 6 人技术团队一键部署
set -e
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "=== 6 人技术团队部署 ==="
cp "$TEMPLATE_DIR/configs/openclaw.json" "$HOME/.openclaw/openclaw.json"
mkdir -p "$HOME/.openclaw/shared/notes"/{research,code,output}
for role in architect coder tester ops; do
    mkdir -p "$HOME/.openclaw/workspace_$role/agent"
done
echo "✅ 部署完成。编辑 openclaw.json 替换占位符后 openclaw gateway restart"
