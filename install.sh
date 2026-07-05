#!/bin/bash

# =============================================================================
# Agent Generator Skill - Installation Script
# =============================================================================
#
# Cross-platform installer for agent-gener skill.
# Supports: macOS, Linux, Windows (via WSL / Git Bash)
#
# Usage:
#   ./install.sh                       # Install to default location
#   ./install.sh --dry-run             # Preview installation without changes
#   ./install.sh --with-security-check # Run redact-secrets.sh after install
#   ./install.sh --verbose             # Show detailed output
#   ./install.sh --target DIR          # Custom install location
#
# Requirements:
#   - OpenClaw installed globally (npm install -g openclaw)
#   - Bash 3.2+ (macOS default) or 4+/5+ (Linux/WSL)
#   - python3 (for JSON validation)
#
# Platform Notes:
#   - macOS:     Works natively with built-in bash
#   - Linux:     Works natively with system bash
#   - Windows:   Run inside WSL 2 or Git Bash (PowerShell not supported)
#
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_OPENCLAW_DIR="$HOME/.npm-global/lib/node_modules/openclaw"
DEFAULT_SKILLS_DIR="$DEFAULT_OPENCLAW_DIR/skills"
SKILL_NAME="agent-gener"
SKILL_VERSION="3.6.0"
PLATFORM="unknown"
PLATFORM_NAME="Unknown"

# Parse arguments
DRY_RUN=false
VERBOSE=false
TARGET_DIR="$DEFAULT_SKILLS_DIR"
SECURITY_CHECK=false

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
        --target)
            TARGET_DIR="$2"
            shift 2
            ;;
        --with-security-check)
            SECURITY_CHECK=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --dry-run                Preview installation without making changes"
            echo "  --verbose                Show detailed output"
            echo "  --target DIR             Install to custom directory"
            echo "  --with-security-check    Run redact-secrets.sh after install (recommended)"
            echo "  -h, --help               Show this help message"
            echo ""
            echo "Platforms supported: macOS, Linux, Windows (WSL / Git Bash)"
            echo ""
            echo "Tip: For production use, add --with-security-check to verify the"
            echo "     installed copy has no leaked credentials before using."
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

# Helper functions
log_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $1"; }
log_verbose() { [ "$VERBOSE" = true ] && echo -e "${BLUE}[VERBOSE]${NC} $1" || true; }

# Detect host platform: macos / linux / windows / unknown
detect_platform() {
    local uname_s
    uname_s=$(uname -s 2>/dev/null || echo "Unknown")
    case "$uname_s" in
        Darwin*)            PLATFORM="macos";   PLATFORM_NAME="macOS" ;;
        Linux*)             PLATFORM="linux";   PLATFORM_NAME="Linux" ;;
        MINGW*|CYGWIN*|MSYS*) PLATFORM="windows"; PLATFORM_NAME="Windows" ;;
        *)                  PLATFORM="unknown"; PLATFORM_NAME="Unknown" ;;
    esac
    log_verbose "Detected platform: $PLATFORM_NAME ($uname_s)"
}

# Display platform-specific note (Windows only)
show_platform_note() {
    case "$PLATFORM" in
        windows)
            echo ""
            echo -e "${YELLOW}========================================${NC}"
            echo -e "${YELLOW}  Windows Notes${NC}"
            echo -e "${YELLOW}========================================${NC}"
            echo ""
            echo "  You're on Windows. agent-gener is bash-based."
            echo "  Run this in one of:"
            echo "    - WSL 2:    wsl --install (then re-run inside WSL)"
            echo "    - Git Bash: https://gitforwindows.org/"
            echo ""
            echo "  See PLATFORM-README.md in the package for details."
            echo ""
            ;;
    esac
}

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."

    # Check if OpenClaw is installed
    if ! command -v openclaw &> /dev/null; then
        log_error "OpenClaw is not installed. Please install it first:"
        echo "  npm install -g openclaw"
        exit 1
    fi

    # Check bash version
    local bash_major="${BASH_VERSINFO[0]}"
    if [ "$bash_major" -lt 3 ]; then
        log_error "Bash 3+ required (found $BASH_VERSION). Please upgrade bash."
        exit 1
    fi
    log_verbose "Bash version: $BASH_VERSION"

    # Check python3
    if ! command -v python3 &> /dev/null; then
        log_warning "python3 not found. Some validation features will be limited."
    fi

    # Check target directory
    if [ ! -d "$TARGET_DIR" ]; then
        if [ "$DRY_RUN" = true ]; then
            log_info "[DRY-RUN] Would create directory: $TARGET_DIR"
        else
            log_verbose "Creating target directory: $TARGET_DIR"
            mkdir -p "$TARGET_DIR"
        fi
    fi

    # Check if skill already exists
    if [ -d "$TARGET_DIR/$SKILL_NAME" ]; then
        log_warning "Skill '$SKILL_NAME' already exists at $TARGET_DIR/$SKILL_NAME"
        read -p "Do you want to overwrite it? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "Installation cancelled."
            exit 0
        fi
    fi

    log_success "Prerequisites check passed."

    # Platform-specific info
    case "$PLATFORM" in
        windows)
            log_info "Detected: Windows"
            log_warning "agent-gener is bash-based. Run in WSL or Git Bash."
            log_info "  - WSL:     https://learn.microsoft.com/windows/wsl/"
            log_info "  - Git Bash: https://gitforwindows.org/"
            ;;
        macos)
            log_verbose "Detected: macOS (built-in bash 3.2+)"
            ;;
        linux)
            log_verbose "Detected: Linux (system bash)"
            ;;
        *)
            log_warning "Unknown platform. Script may not work as expected."
            ;;
    esac
}

# Install skill
install_skill() {
    log_info "Installing agent-gener skill v$SKILL_VERSION for $PLATFORM_NAME..."

    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would copy files from $SCRIPT_DIR to $TARGET_DIR/$SKILL_NAME"
        log_info "[DRY-RUN] Files to copy (first 20):"
        find "$SCRIPT_DIR" -type f | grep -v ".git" | sed "s|$SCRIPT_DIR||" | head -20
        return 0
    fi

    if [ -d "$TARGET_DIR/$SKILL_NAME" ]; then
        log_verbose "Removing existing skill..."
        rm -rf "$TARGET_DIR/$SKILL_NAME"
    fi

    log_verbose "Copying skill files..."
    cp -r "$SCRIPT_DIR" "$TARGET_DIR/$SKILL_NAME"

    if [ -d "$TARGET_DIR/$SKILL_NAME/.git" ]; then
        log_verbose "Removing .git directory..."
        rm -rf "$TARGET_DIR/$SKILL_NAME/.git"
    fi

    log_verbose "Setting file permissions..."
    chmod 755 "$TARGET_DIR/$SKILL_NAME/scripts"/*.sh 2>/dev/null || true
    chmod 644 "$TARGET_DIR/$SKILL_NAME"/*.md 2>/dev/null || true
    chmod 644 "$TARGET_DIR/$SKILL_NAME"/*.json 2>/dev/null || true

    log_success "Skill installed to $TARGET_DIR/$SKILL_NAME"
}

# Verify installation
verify_installation() {
    log_info "Verifying installation..."

    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would verify installation"
        return 0
    fi

    local required_files=(
        "SKILL.md"
        "README.md"
        "scripts/create-agent-with-feishu.sh"
        "scripts/validate-agent.sh"
        "scripts/redact-secrets.sh"
    )

    local missing_files=()
    for file in "${required_files[@]}"; do
        if [ ! -f "$TARGET_DIR/$SKILL_NAME/$file" ]; then
            missing_files+=("$file")
        fi
    done

    if [ ${#missing_files[@]} -gt 0 ]; then
        log_error "Missing required files:"
        for file in "${missing_files[@]}"; do
            echo "  - $file"
        done
        exit 1
    fi

    if [ ! -x "$TARGET_DIR/$SKILL_NAME/scripts/create-agent-with-feishu.sh" ]; then
        log_warning "Script is not executable. Fixing..."
        chmod +x "$TARGET_DIR/$SKILL_NAME/scripts"/*.sh
    fi

    log_success "Installation verified successfully!"
}

# Show next steps
show_next_steps() {
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Installation Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo "The agent-gener skill v$SKILL_VERSION has been installed for $PLATFORM_NAME."
    echo ""

    # Windows-specific post-install guidance
    case "$PLATFORM" in
        windows)
            cat << 'WINDOWS_NEXT_STEPS'
[Windows] What to do next:
  1. Restart OpenClaw Gateway in PowerShell (NOT in WSL/Git Bash):
     Open PowerShell (regular, no admin needed) and run:
       openclaw gateway restart
     (Doing this in PowerShell keeps the WebSocket stable.)

  2. Then come back to WSL or Git Bash for the rest:
     ~/.npm-global/lib/node_modules/openclaw/skills/agent-gener/scripts/diagnose.sh

  3. PowerShell <-> WSL/Git Bash cheatsheet:
     - From PowerShell to run bash script: wsl bash -c "<cmd>"
     - From WSL/Git Bash to open Windows Explorer: explorer.exe .

  4. Common gotchas:
     - PowerShell can't run install.sh / diagnose.sh directly. Always WSL or Git Bash.
     - WSL2 networking can be flaky for Feishu WebSocket. If disconnect happens,
       re-run openclaw gateway restart in PowerShell.
WINDOWS_NEXT_STEPS
            echo ""
            ;;
        *)
            echo "Next steps:"
            echo "  1. Create your first agent:"
            echo "     $TARGET_DIR/$SKILL_NAME/scripts/create-agent-with-feishu.sh \\"
            echo "       --role customer-service \\"
            echo "       --feishu-app-id YOUR_APP_ID \\"
            echo "       --feishu-app-secret YOUR_APP_SECRET"
            echo ""
            echo "  2. Validate the configuration:"
            echo "     $TARGET_DIR/$SKILL_NAME/scripts/validate-config.sh --all"
            echo ""
            echo "  3. Run health diagnostics:"
            echo "     $TARGET_DIR/$SKILL_NAME/scripts/diagnose.sh"
            echo ""
            echo "  4. Restart OpenClaw Gateway:"
            echo "     openclaw gateway restart"
            echo ""
            ;;
    esac

    echo "For more information, see:"
    echo "  - Quick Start: $TARGET_DIR/$SKILL_NAME/references/QUICKSTART.md"
    echo "  - Documentation: $TARGET_DIR/$SKILL_NAME/SKILL.md"
    echo "  - Troubleshooting: $TARGET_DIR/$SKILL_NAME/references/TROUBLESHOOTING.md"
    echo "  - INSTALLATION-GUIDE.md (multi-OS guide)"
    echo "  - DOWNLOAD-GUIDE.md (which package matches your OS)"
    echo ""
}

# Security pre-check (optional, via --with-security-check)
run_security_check() {
    if [ "$SECURITY_CHECK" = false ]; then
        return 0
    fi

    log_info "Running security pre-check..."

    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY-RUN] Would run redact-secrets.sh --strict"
        return 0
    fi

    local redact_script="$TARGET_DIR/$SKILL_NAME/scripts/redact-secrets.sh"
    if [ ! -f "$redact_script" ]; then
        log_warning "redact-secrets.sh not found, skipping"
        return 0
    fi

    if (cd "$TARGET_DIR/$SKILL_NAME" && bash scripts/redact-secrets.sh --strict 2>&1 | tail -15); then
        log_success "Security pre-check passed"
    else
        log_error "Security pre-check FAILED - possible credential leak!"
        log_error "Do NOT use this installation. Contact skill maintainer."
        exit 1
    fi
}

# Main execution
main() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Agent Generator Skill Installer${NC}"
    echo -e "${BLUE}  Version: $SKILL_VERSION${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""

    detect_platform
    check_prerequisites
    install_skill
    verify_installation
    run_security_check
    show_platform_note

    if [ "$DRY_RUN" = true ]; then
        echo ""
        log_info "Dry run completed. No changes were made."
        echo "Run without --dry-run to perform actual installation."
    else
        show_next_steps
    fi
}

main "$@"
