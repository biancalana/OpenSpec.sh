#!/bin/bash
# AI Tool Detection Utilities

# Detect if Crush is available in project
detect_crush() {
    local project_dir="$1"
    
    # Check for .crush directory
    if [ -d "$project_dir/.crush" ]; then
        return 0
    fi
    
    # Check for Crush in PATH
    if command -v crush >/dev/null 2>&1; then
        return 0
    fi
    
    return 1
}

# Detect if GitHub Copilot is available in project
detect_github_copilot() {
    local project_dir="$1"
    
    # Check for .github directory
    if [ -d "$project_dir/.github" ]; then
        return 0
    fi
    
    # Check for VS Code with Copilot extension
    if [ -d "$project_dir/.vscode" ] && command -v code >/dev/null 2>&1; then
        return 0
    fi
    
    return 1
}

# Detect all available AI tools
detect_available_tools() {
    local project_dir="$1"
    local available_tools=""
    
    if detect_crush "$project_dir"; then
        available_tools="$available_tools crush"
    fi
    
    if detect_github_copilot "$project_dir"; then
        available_tools="$available_tools github-copilot"
    fi
    
    echo "$available_tools"
}

# Check if a specific tool is available
is_tool_available() {
    local tool="$1"
    local project_dir="${2:-.}"
    
    case "$tool" in
        "crush")
            detect_crush "$project_dir"
            ;;
        "github-copilot")
            detect_github_copilot "$project_dir"
            ;;
        *)
            return 1
            ;;
    esac
}

# List detected tools with status
list_detected_tools() {
    local project_dir="${1:-.}"
    
    log_info "AI Tool Detection:"
    echo ""
    
    for tool in crush github-copilot; do
        if is_tool_available "$tool" "$project_dir"; then
            echo "  ✓ $tool - Available"
        else
            echo "  ✗ $tool - Not detected"
        fi
    done
    
    echo ""
}