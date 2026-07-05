#!/bin/bash

# =============================================================================
# Agent Generator Skill - Update Script
# =============================================================================
# 
# This script updates the agent-gener skill to the latest version from GitHub.
#
# Usage:
#   ./update.sh                     # Update to latest version
#   ./update.sh --dry-run           # Preview update without changes
#   ./update.sh --verbose           # Show detailed output
#   ./update.sh --version v3.3.0    # Update to specific version
#
# Requirements:
#   - OpenClaw installed globally
#   - Git installed
#   - Existing agent-gener skill installation
#
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_OPENCLAW_DIR="$HOME/.npm-global/lib/node_modules/openclaw"
DEFAULT_SKILLS_DIR="$DEFAULT_OPENCLAW_DIR/skills"
SKILL_NAME="agent-gener"
GITHUB_REPO="https://github.com/openclaw/skill-agent-gener.git"
TEMP_DIR="/tmp/agent-gener-update-$$"

# Parse arguments
DRY_RUN=false
VERBOSE=false
TARGET_VERSION=""
SKIP_BACKUP=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        --version)
            TARGET_VERSION="$2"
            shift 2
            ;;
        --skip-backup)
            SKIP_BACKUP=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --dry-run         Preview update without making changes"
            echo "  --verbose         Show detailed output"
            echo "  --version VER     Update to specific version (default: latest)"
            echo "  --skip-backup     Skip backup of current installation"
            echo "  -h, --help        Show this help message"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

# Helper functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_verbose() {
    if [ "$VERBOSE" = true ]; then
        echo -e "${BLUE}[VERBOSE]${NC} $1"
    fi
}

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    # Check if skill is installed
    if [ ! -d "$SCRIPT_DIR" ]; then
        log_error "agent-gener skill not found at $SCRIPT_DIR"
        echo "Please install it first using install.sh"
        exit 1
    fi
    
    # Check if Git is available
    if ! command -v git &> /dev/null; then
        log_error "Git is not installed. Please install Git first."
        exit 1
    fi
    
    # Get current version
    if [ -f "$SCRIPT_DIR/skill.json" ]; then
        CURRENT_VERSION=$(grep -o '"version": "[^"]*"' "$SCRIPT_DIR/skill.json" | cut -d'"' -f4)
        log_info "Current version: $CURRENT_VERSION"
    else
        log_warning "skill.json not found, cannot determine current version"
        CURRENT_VERSION="unknown"
    fi
    
    log_success "Prerequisites check passed."
}

# Backup current installation
backup_current() {
    if [ "$SKIP_BACKUP" = true ]; then
        log_info "Skipping backup as requested."
        return 0
    fi
    
    local backup_dir="$HOME/.openclaw/backups/agent-gener-$(date +%Y%m%d-%H%M%S)"
    
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would backup current installation to: $backup_dir"
        return 0
    fi
    
    log_verbose "Creating backup directory: $backup_dir"
    mkdir -p "$backup_dir"
    
    log_verbose "Backing up current installation..."
    cp -r "$SCRIPT_DIR" "$backup_dir/"
    
    log_success "Backup created at: $backup_dir"
    echo "  You can restore manually if needed:"
    echo "  cp -r $backup_dir/* $SCRIPT_DIR/"
}

# Download new version
download_new_version() {
    log_info "Downloading agent-gener skill from GitHub..."
    
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would clone $GITHUB_REPO to $TEMP_DIR"
        if [ -n "$TARGET_VERSION" ]; then
            log_info "[DRY-RUN] Would checkout version: $TARGET_VERSION"
        else
            log_info "[DRY-RUN] Would use latest version from main branch"
        fi
        return 0
    fi
    
    # Create temp directory
    rm -rf "$TEMP_DIR"
    mkdir -p "$TEMP_DIR"
    
    # Clone repository
    log_verbose "Cloning repository..."
    git clone --depth 1 "$GITHUB_REPO" "$TEMP_DIR/repo" 2>/dev/null
    
    # Checkout specific version if requested
    if [ -n "$TARGET_VERSION" ]; then
        log_verbose "Checking out version: $TARGET_VERSION"
        cd "$TEMP_DIR/repo"
        git fetch --tags
        git checkout "tags/$TARGET_VERSION" 2>/dev/null || {
            log_error "Version $TARGET_VERSION not found in repository"
            exit 1
        }
        cd - > /dev/null
    fi
    
    log_success "Downloaded to temporary directory."
}

# Install new version
install_new_version() {
    log_info "Installing new version..."
    
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would copy files from $TEMP_DIR/repo to $SCRIPT_DIR"
        return 0
    fi
    
    # Preserve user configurations if they exist
    local preserve_files=()
    if [ -f "$SCRIPT_DIR/team-config.json" ]; then
        preserve_files+=("team-config.json")
    fi
    
    # Remove old files (except preserved)
    log_verbose "Removing old installation..."
    find "$SCRIPT_DIR" -mindepth 1 -maxdepth 1 ! -name "${preserve_files[@]}" -exec rm -rf {} \;
    
    # Copy new files
    log_verbose "Copying new files..."
    cp -r "$TEMP_DIR/repo/"* "$SCRIPT_DIR/"
    
    # Restore preserved files
    for file in "${preserve_files[@]}"; do
        if [ -f "$TEMP_DIR/repo/$file" ]; then
            log_verbose "Preserved file $file exists in new version, keeping new version."
        fi
    done
    
    # Set permissions
    log_verbose "Setting file permissions..."
    chmod 755 "$SCRIPT_DIR/scripts"/*.sh 2>/dev/null || true
    chmod 644 "$SCRIPT_DIR"/*.md 2>/dev/null || true
    chmod 644 "$SCRIPT_DIR"/*.json 2>/dev/null || true
    
    # Get new version
    if [ -f "$SCRIPT_DIR/skill.json" ]; then
        NEW_VERSION=$(grep -o '"version": "[^"]*"' "$SCRIPT_DIR/skill.json" | cut -d'"' -f4)
        log_success "Updated to version: $NEW_VERSION"
    else
        log_success "Update completed."
    fi
}

# Cleanup
cleanup() {
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would cleanup temporary directory: $TEMP_DIR"
        return 0
    fi
    
    log_verbose "Cleaning up temporary files..."
    rm -rf "$TEMP_DIR"
}

# Verify update
verify_update() {
    log_info "Verifying update..."
    
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would verify update"
        return 0
    fi
    
    # Check required files
    local required_files=(
        "SKILL.md"
        "README.md"
        "scripts/create-agent-with-feishu.sh"
        "scripts/validate-agent.sh"
    )
    
    local missing_files=()
    for file in "${required_files[@]}"; do
        if [ ! -f "$SCRIPT_DIR/$file" ]; then
            missing_files+=("$file")
        fi
    done
    
    if [ ${#missing_files[@]} -gt 0 ]; then
        log_error "Missing required files after update:"
        for file in "${missing_files[@]}"; do
            echo "  - $file"
        done
        echo ""
        log_warning "You may need to restore from backup."
        exit 1
    fi
    
    log_success "Update verified successfully!"
}

# Show changelog
show_changelog() {
    if [ "$DRY_RUN" = true ]; then
        return 0
    fi
    
    if [ -f "$SCRIPT_DIR/CHANGELOG.md" ]; then
        echo ""
        echo -e "${BLUE}========================================${NC}"
        echo -e "${BLUE}  Latest Changes${NC}"
        echo -e "${BLUE}========================================${NC}"
        echo ""
        head -50 "$SCRIPT_DIR/CHANGELOG.md"
        echo ""
        echo "For full changelog, see: $SCRIPT_DIR/CHANGELOG.md"
        echo ""
    fi
}

# Show next steps
show_next_steps() {
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Update Complete! 🎉${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    
    if [ -n "$NEW_VERSION" ] && [ "$CURRENT_VERSION" != "$NEW_VERSION" ]; then
        echo "Updated from v$CURRENT_VERSION to v$NEW_VERSION"
        echo ""
    fi
    
    echo "Next steps:"
    echo "  1. Review changes in CHANGELOG.md"
    echo "  2. Test your existing agents:"
    echo "     openclaw agents list"
    echo "  3. Validate agents if needed:"
    echo "     $SCRIPT_DIR/scripts/validate-agent.sh --role <your-agent>"
    echo ""
    echo "If you encounter any issues, you can restore from backup:"
    echo "  cp -r ~/.openclaw/backups/agent-gener-*/ $SCRIPT_DIR/"
    echo ""
}

# Main execution
main() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Agent Generator Skill Updater${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
    
    check_prerequisites
    backup_current
    download_new_version
    install_new_version
    verify_update
    cleanup
    show_changelog
    show_next_steps
}

# Trap for cleanup on error
trap cleanup EXIT

main "$@"
