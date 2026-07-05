#!/bin/bash
# 批量配置 Agent 模型脚本
# 用于为多 agent 团队快速配置不同的 AI 模型

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 配置示例
declare -A ROLE_MODELS=(
    ["manager"]="modelstudio/qwen3.5-plus"
    ["researcher"]="modelstudio/qwen3-max-2026-01-23"
    ["editor"]="modelstudio/qwen3-max-2026-01-23"
    ["coder"]="modelstudio/qwen3-coder-next"
    ["designer"]="modelstudio/qwen3.5-plus"
    ["video-editor"]="modelstudio/qwen3.5-plus"
    ["analyst"]="modelstudio/MiniMax-M2.5"
    ["operator"]="modelstudio/qwen3.5-plus"
)

# 使用帮助
show_help() {
    echo -e "${BLUE}===========================================${NC}"
    echo -e "${BLUE}  批量配置 Agent 模型脚本 v1.0${NC}"
    echo -e "${BLUE}===========================================${NC}"
    echo ""
    echo "用法：$0 [选项]"
    echo ""
    echo "选项:"
    echo "  --role <role>     指定 agent 角色名"
    echo "  --model <model>   指定模型 ID"
    echo "  --preset          使用预设配置（推荐）"
    echo "  --list            列出所有预设配置"
    echo "  --dry-run         预览配置，不实际修改"
    echo "  -h, --help        显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 --preset                    # 使用预设配置所有 agent"
    echo "  $0 --role coder --model qwen3-coder-next"
    echo "  $0 --list                      # 查看所有预设"
    echo "  $0 --dry-run --preset          # 预览配置"
    echo ""
}

# 列出预设配置
list_presets() {
    echo -e "${BLUE}===========================================${NC}"
    echo -e "${BLUE}  预设模型配置${NC}"
    echo -e "${BLUE}===========================================${NC}"
    echo ""
    printf "%-20s %-40s\\n" "${YELLOW}角色${NC}" "${YELLOW}推荐模型${NC}"
    echo "-------------------------------------------"
    for role in "${!ROLE_MODELS[@]}"; do
        printf "%-20s %-40s\\n" "$role" "${GREEN}${ROLE_MODELS[$role]}${NC}"
    done
    echo ""
}

# 配置单个 agent 的模型
configure_model() {
    local role=$1
    local model=$2
    local dry_run=$3
    
    local workspace="$HOME/.openclaw/workspace_${role}"
    local agent_dir="$HOME/.openclaw/agents/${role}/agent"
    local models_file="${agent_dir}/models.json"
    local config_file="${workspace}/openclaw.json"
    
    # 检查 agent 是否存在
    if [ ! -d "$workspace" ]; then
        echo -e "${RED}✗ Agent '${role}' 不存在：${workspace}${NC}"
        return 1
    fi
    
    echo -e "${BLUE}正在配置 ${role} 的模型...${NC}"
    
    if [ "$dry_run" = "true" ]; then
        echo -e "${YELLOW}[预览] 将执行以下操作:${NC}"
        echo "  - 更新：${models_file}"
        echo "  - 更新：${config_file}"
        echo "  - 模型：${model}"
        echo ""
        return 0
    fi
    
    # 备份原配置
    if [ -f "$models_file" ]; then
        cp "$models_file" "${models_file}.bak"
        echo -e "${GREEN}✓ 已备份 models.json${NC}"
    fi
    
    # 更新 models.json
    if [ -f "$models_file" ]; then
        # 如果文件存在，添加新模型配置
        cat > "$models_file" << EOF
{
  "models": {
    "${model}": {
      "alias": "${role^} Model"
    },
    "modelstudio/qwen3.5-plus": {
      "alias": "Qwen"
    }
  },
  "model": {
    "primary": "${model}"
  }
}
EOF
    else
        # 创建新文件
        cat > "$models_file" << EOF
{
  "models": {
    "${model}": {
      "alias": "${role^} Model"
    },
    "modelstudio/qwen3.5-plus": {
      "alias": "Qwen"
    }
  },
  "model": {
    "primary": "${model}"
  }
}
EOF
    fi
    echo -e "${GREEN}✓ 已更新 models.json${NC}"
    
    # 更新 openclaw.json (如果存在)
    if [ -f "$config_file" ]; then
        # 使用 sed 更新 model.primary
        if grep -q '"model":' "$config_file"; then
            # 已存在 model 配置，更新 primary
            sed -i.bak 's|"primary": "[^"]*"|"primary": "'"${model}"'"|' "$config_file"
        else
            # 添加 model 配置
            # 这里简化处理，实际需要更复杂的 JSON 操作
            echo -e "${YELLOW}⚠ 需要手动更新 openclaw.json 的 model.primary${NC}"
        fi
        echo -e "${GREEN}✓ 已更新 openclaw.json${NC}"
    fi
    
    echo -e "${GREEN}✓ ${role} 模型配置完成！${NC}"
    echo ""
}

# 批量配置所有 agent
configure_all() {
    local dry_run=$1
    
    echo -e "${BLUE}===========================================${NC}"
    echo -e "${BLUE}  批量配置 Agent 模型${NC}"
    echo -e "${BLUE}===========================================${NC}"
    echo ""
    
    for role in "${!ROLE_MODELS[@]}"; do
        configure_model "$role" "${ROLE_MODELS[$role]}" "$dry_run"
    done
    
    echo -e "${BLUE}===========================================${NC}"
    echo -e "${GREEN}✓ 所有 agent 模型配置完成！${NC}"
    echo -e "${BLUE}===========================================${NC}"
    echo ""
    echo -e "${YELLOW}请执行以下命令使配置生效:${NC}"
    echo "  openclaw gateway restart"
    echo ""
    echo -e "${YELLOW}验证配置:${NC}"
    echo "  openclaw agents list"
    echo ""
}

# 主函数
main() {
    local role=""
    local model=""
    local use_preset=false
    local list_presets_flag=false
    local dry_run=false
    
    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            --role)
                role="$2"
                shift 2
                ;;
            --model)
                model="$2"
                shift 2
                ;;
            --preset)
                use_preset=true
                shift
                ;;
            --list)
                list_presets_flag=true
                shift
                ;;
            --dry-run)
                dry_run=true
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                echo -e "${RED}未知选项：$1${NC}"
                show_help
                exit 1
                ;;
        esac
    done
    
    # 执行操作
    if [ "$list_presets_flag" = true ]; then
        list_presets
        exit 0
    fi
    
    if [ "$use_preset" = true ]; then
        configure_all "$dry_run"
        exit 0
    fi
    
    if [ -n "$role" ] && [ -n "$model" ]; then
        configure_model "$role" "$model" "$dry_run"
        exit 0
    fi
    
    # 没有参数，显示帮助
    show_help
}

# 执行主函数
main "$@"
