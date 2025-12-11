#!/bin/bash
# OpenSpec POSIX Bash Implementation
# Minimal version for environments without Node.js

set -euo pipefail

# Configuration
readonly OPENSPEC_DIR="openspec"
readonly VERSION="0.16.0"

# Colors (if supported)
if [ -t 1 ] && command -v tput >/dev/null 2>&1; then
    RED=$(tput setaf 1)
    GREEN=$(tput setaf 2)
    YELLOW=$(tput setaf 3)
    BLUE=$(tput setaf 4)
    RESET=$(tput sgr0)
else
    RED="" GREEN="" YELLOW="" BLUE="" RESET=""
fi

# Logging functions
log_info() { echo -e "${BLUE}[INFO]${RESET} $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${RESET} $*"; }
log_warning() { echo -e "${YELLOW}[WARNING]${RESET} $*"; }
log_error() { echo -e "${RED}[ERROR]${RESET} $*" >&2; }

# Create directory structure
create_structure() {
    local base_dir="${1:-.}"
    mkdir -p "$base_dir/$OPENSPEC_DIR"/{specs,changes,changes/archive}
    mkdir -p "$base_dir/$OPENSPEC_DIR/specs"
    log_success "Created OpenSpec directory structure"
}

# Initialize OpenSpec
openspec_init() {
    local target_path="${1:-.}"
    local tools="${2:-none}"
    
    log_info "Initializing OpenSpec in: $target_path"
    create_structure "$target_path"
    
    # Create project.md template
    cat > "$target_path/$OPENSPEC_DIR/project.md" << 'EOF'
# Project Context

## Project Overview
<!-- Add project description and goals -->

## Tech Stack
<!-- List your technologies and frameworks -->

## Conventions
<!-- Document your coding standards and patterns -->

## Architecture
<!-- Describe system architecture and key components -->
EOF

    # Create basic AGENTS.md
    cat > "$target_path/AGENTS.md" << 'EOF'
# OpenSpec Instructions

This project uses OpenSpec for spec-driven development.

## Key Directories
- `openspec/specs/` - Current specifications (source of truth)
- `openspec/changes/` - Change proposals and tasks
- `openspec/project.md` - Project context and conventions

## Workflow
1. Create change proposals for new features
2. Review and refine specifications
3. Implement tasks based on approved specs
4. Archive completed changes to update specs

Use `openspec list` to see active changes.
EOF

    # Create sample change template
    cat > "$target_path/$OPENSPEC_DIR/changes/TEMPLATE.md" << 'EOF'
# Change: [feature-name]

## Proposal
<!-- What and why -->

## Tasks
- [ ] Task 1: Description
- [ ] Task 2: Description

## Design Notes
<!-- Technical decisions (optional) -->
EOF

    log_success "OpenSpec initialized successfully!"
    log_info "Next steps:"
    echo "  1. Edit openspec/project.md with your project context"
    echo "  2. Create change proposals in openspec/changes/"
    echo "  3. Run 'openspec list' to view changes"
}

# List changes or specs
openspec_list() {
    local mode="${1:-changes}"
    local target_path="${2:-.}"
    
    if [ ! -d "$target_path/$OPENSPEC_DIR" ]; then
        log_error "OpenSpec not initialized in $target_path"
        return 1
    fi
    
    case "$mode" in
        "changes")
            log_info "Active changes:"
            find "$target_path/$OPENSPEC_DIR/changes" -maxdepth 1 -type d ! -path "*changes*" ! -path "*archive*" | while read -r dir; do
                if [ -d "$dir" ]; then
                    basename "$dir"
                fi
            done
            ;;
        "specs")
            log_info "Specifications:"
            find "$target_path/$OPENSPEC_DIR/specs" -type f -name "*.md" | while read -r file; do
                echo "${file#$target_path/$OPENSPEC_DIR/specs/}"
            done
            ;;
    esac
}

# Validate change or spec
openspec_validate() {
    local item_name="$1"
    local target_path="${2:-.}"
    
    if [ -z "$item_name" ]; then
        log_error "Please specify a change or spec name to validate"
        return 1
    fi
    
    # Check if it's a change
    local change_path="$target_path/$OPENSPEC_DIR/changes/$item_name"
    if [ -d "$change_path" ]; then
        log_info "Validating change: $item_name"
        
        # Check for required files
        local required_files=("proposal.md" "tasks.md")
        for file in "${required_files[@]}"; do
            if [ ! -f "$change_path/$file" ]; then
                log_error "Missing required file: $file"
                return 1
            fi
        done
        
        # Check for spec updates
        if [ -d "$change_path/specs" ]; then
            local spec_count=$(find "$change_path/specs" -name "*.md" | wc -l)
            if [ "$spec_count" -gt 0 ]; then
                log_success "Found $spec_count spec update(s)"
            fi
        fi
        
        log_success "Change validation passed"
        return 0
    fi
    
    # Check if it's a spec
    local spec_path="$target_path/$OPENSPEC_DIR/specs/$item_name"
    if [ -f "$spec_path" ]; then
        log_info "Validating spec: $item_name"
        
        # Basic structure checks
        if ! grep -q "## Purpose" "$spec_path"; then
            log_warning "Consider adding '## Purpose' section"
        fi
        
        if ! grep -q "## Requirements" "$spec_path"; then
            log_warning "Consider adding '## Requirements' section"
        fi
        
        log_success "Spec validation passed"
        return 0
    fi
    
    log_error "Not found: $item_name (tried changes/ and specs/)"
    return 1
}

# Archive change
openspec_archive() {
    local change_name="$1"
    local target_path="${2:-.}"
    local confirm="${3:-yes}"
    
    if [ -z "$change_name" ]; then
        log_error "Please specify a change name to archive"
        return 1
    fi
    
    local change_path="$target_path/$OPENSPEC_DIR/changes/$change_name"
    local archive_path="$target_path/$OPENSPEC_DIR/changes/archive/$(date +%Y-%m-%d)-$change_name"
    
    if [ ! -d "$change_path" ]; then
        log_error "Change not found: $change_name"
        return 1
    fi
    
    if [ "$confirm" = "yes" ]; then
        echo "This will archive the change '$change_name' and merge any spec updates."
        read -p "Continue? (y/N) " -r
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "Archive cancelled"
            return 0
        fi
    fi
    
    # Move to archive
    mv "$change_path" "$archive_path"
    
    # Merge spec updates if they exist
    if [ -d "$archive_path/specs" ]; then
        log_info "Merging spec updates..."
        find "$archive_path/specs" -name "*.md" | while read -r spec_file; do
            local rel_path="${spec_file#$archive_path/specs/}"
            local target_spec="$target_path/$OPENSPEC_DIR/specs/$rel_path"
            local target_dir=$(dirname "$target_spec")
            
            mkdir -p "$target_dir"
            
            # Simple merge - prepend delta to existing spec
            if [ -f "$target_spec" ]; then
                {
                    echo "# Updated Specification"
                    echo ""
                    cat "$spec_file"
                    echo ""
                    echo "---"
                    echo ""
                    cat "$target_spec"
                } > "$target_spec.tmp"
                mv "$target_spec.tmp" "$target_spec"
            else
                cp "$spec_file" "$target_spec"
            fi
        done
    fi
    
    log_success "Change '$change_name' archived successfully"
}

# Show help
openspec_help() {
    cat << EOF
OpenSpec v$VERSION - Minimal POSIX Implementation

USAGE:
    openspec <command> [options]

COMMANDS:
    init [path]         Initialize OpenSpec in project
    list [mode]         List changes (default) or specs (use --specs)
    validate <name>     Validate a change or spec
    archive <name>      Archive a completed change
    help                Show this help message

EXAMPLES:
    openspec init                    # Initialize in current directory
    openspec init my-project         # Initialize in subdirectory
    openspec list                    # List active changes
    openspec list --specs            # List specifications
    openspec validate my-feature     # Validate change
    openspec archive my-feature      # Archive change

For full functionality, use the Node.js version:
    npm install -g @fission-ai/openspec
EOF
}

# Main entry point
main() {
    case "${1:-help}" in
        "init")
            openspec_init "${2:-.}" "${3:-none}"
            ;;
        "list")
            if [ "${2:-}" = "--specs" ]; then
                openspec_list "specs" "${3:-.}"
            else
                openspec_list "changes" "${2:-.}"
            fi
            ;;
        "validate")
            openspec_validate "$2" "${3:-.}"
            ;;
        "archive")
            local confirm="yes"
            if [ "${3:-}" = "-y" ] || [ "${3:-}" = "--yes" ]; then
                confirm="no"
            fi
            openspec_archive "$2" "${3:-.}" "$confirm"
            ;;
        "version"|"-v"|"--version")
            echo "OpenSpec v$VERSION (POSIX implementation)"
            ;;
        "help"|"-h"|"--help")
            openspec_help
            ;;
        *)
            log_error "Unknown command: $1"
            openspec_help
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@"