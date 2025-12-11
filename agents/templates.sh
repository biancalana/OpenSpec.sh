#!/bin/bash
# Template System for OpenSpec.sh AI Integration

# Load and process templates
load_template() {
    local template_file="$1"
    local output_file="$2"
    local template_vars="$3"
    
    if [ ! -f "$template_file" ]; then
        log_error "Template not found: $template_file"
        return 1
    fi
    
    # Read template content
    local content
    content=$(cat "$template_file")
    
    # Simple variable substitution (using ${VAR} syntax)
    local var_name var_value
    for var_entry in $template_vars; do
        var_name=$(echo "$var_entry" | cut -d'=' -f1)
        var_value=$(echo "$var_entry" | cut -d'=' -f2-)
        content=$(echo "$content" | sed "s/\${$var_name}/$var_value/g")
    done
    
    # Write to output file
    echo "$content" > "$output_file"
    log_success "Generated: $output_file"
}

# Create directory if it doesn't exist
ensure_directory() {
    local dir_path="$1"
    if [ ! -d "$dir_path" ]; then
        mkdir -p "$dir_path"
        log_info "Created directory: $dir_path"
    fi
}

# Generate file from template with proper directory structure
generate_from_template() {
    local tool="$1"
    local template_name="$2"
    local output_path="$3"
    local template_vars="$4"
    
    local template_dir="$(cd "$(dirname "$0")/templates/$tool" && pwd)"
    local template_file="$template_dir/$template_name"
    
    # Ensure output directory exists
    ensure_directory "$(dirname "$output_path")"
    
    # Generate file from template
    load_template "$template_file" "$output_path" "$template_vars"
}

# Generate all templates for a tool
generate_all_templates() {
    local tool="$1"
    local target_dir="$2"
    
    local template_dir="$(cd "$(dirname "$0")/templates/$tool" && pwd)"
    
    if [ ! -d "$template_dir" ]; then
        log_error "Template directory not found: $template_dir"
        return 1
    fi
    
    # Find all template files
    find "$template_dir" -type f -name "*.template" | while read -r template_file; do
        local template_name=$(basename "$template_file" .template)
        local output_name=$(echo "$template_name" | sed 's/_/-/g')
        generate_from_template "$tool" "$template_name.template" "$target_dir/$output_name" ""
    done
}

# Check if template exists for a tool
template_exists() {
    local tool="$1"
    local template_name="$2"
    
    local template_file="$(cd "$(dirname "$0")/templates/$tool" && pwd)/$template_name.template"
    [ -f "$template_file" ]
}