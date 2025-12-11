#!/bin/bash
# AI Tool Registry for OpenSpec.sh

# List of supported AI tools
readonly SUPPORTED_TOOLS="crush github-copilot"

# Check if a tool is supported
is_tool_supported() {
    local tool="$1"
    case "$tool" in
        "crush"|"github-copilot")
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# Get tool directory
get_tool_dir() {
    echo "$(dirname "$0")/agents/tools"
}

# Get template directory for a tool
get_template_dir() {
    local tool="$1"
    echo "$(dirname "$0")/agents/templates/$tool"
}

# List all supported tools
list_supported_tools() {
    echo "$SUPPORTED_TOOLS" | tr ' ' '\n'
}

# Parse tools argument and return list of tools
parse_tools_arg() {
    local tools_arg="$1"
    local tools_list=""
    
    if [ "$tools_arg" = "none" ] || [ -z "$tools_arg" ]; then
        echo ""
        return
    fi
    
    if [ "$tools_arg" = "all" ]; then
        echo "$SUPPORTED_TOOLS"
        return
    fi
    
    local first=true

    for tool in $(echo $tools_arg | tr ',' '\n')
    do
        if is_tool_supported "$tool"; then
            if [ "$first" = "true" ]; then
                tools_list="$tool"
                first=false
            else
                tools_list="$tools_list $tool"
            fi
        else
            log_error "Unsupported tool: $tool"
            echo "Supported tools: $SUPPORTED_TOOLS" >&2
            exit 1
        fi
    done
    
    echo "$tools_list"
}

# Configure a specific tool
configure_tool() {
    local tool="$1"
    local target_dir="$2"
    
    if ! is_tool_supported "$tool"; then
        log_error "Unsupported tool: $tool"
        return 
    fi
    
    local tool_script="$(get_tool_dir)/${tool}.sh"
    if [ -f "$tool_script" ]; then
        . "$tool_script"
        # Convert hyphens to underscores for function names
        local func_name="configure_$(echo "$tool" | tr '-' '_')"
        $func_name "$target_dir"
    else
        log_error "Tool configurator not found: $tool_script"
        return 1
    fi
}

# Configure all specified tools
configure_tools() {
    local tools="$1"
    local target_dir="$2"
    
    for tool in $tools; do
        configure_tool "$tool" "$target_dir"
    done
}