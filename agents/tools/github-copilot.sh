#!/bin/bash
# GitHub Copilot Tool Configurator

# Logging functions (fallback if not already defined)
if ! command -v log_info >/dev/null 2>&1; then
    log_info() { echo "[INFO] $*"; }
    log_success() { echo "[SUCCESS] $*"; }
    log_warning() { echo "[WARNING] $*"; }
    log_error() { echo "[ERROR] $*" >&2; }
fi

# Configure GitHub Copilot for OpenSpec
configure_github_copilot() {
    local target_dir="$1"
    
    log_info "Configuring GitHub Copilot integration..."
    
    # Create .github directory structure
    local github_dir="$target_dir/.github"
    local prompts_dir="$github_dir/prompts"
    
    mkdir -p "$prompts_dir"
    
    # Generate prompts
    generate_github_copilot_proposal "$prompts_dir"
    generate_github_copilot_apply "$prompts_dir"
    generate_github_copilot_archive "$prompts_dir"
    
    log_success "GitHub Copilot integration configured"
}

# Generate openspec-proposal prompt
generate_github_copilot_proposal() {
    local output_dir="$1"
    
    cat > "$output_dir/openspec-proposal" << 'EOF'
# OpenSpec: Create Change Proposal

I'll help you create a new OpenSpec change proposal. Please provide:

1. **Feature/Change Name**: What would you like to implement?
2. **Brief Description**: What problem does this solve?
3. **Requirements**: Any specific requirements or constraints?

Once you provide this information, I'll create a properly structured OpenSpec change with:
- A detailed proposal.md
- A task breakdown in tasks.md
- Appropriate spec deltas for changes

## Guardrails
- Favor straightforward, minimal implementations first and add complexity only when it is requested or clearly required.
- Keep changes tightly scoped to the requested outcome.
- Refer to `openspec/AGENTS.md` (located inside `openspec/` directory) if you need additional OpenSpec conventions or clarifications.

## References
- Use `openspec list` to see existing changes.
- Use `openspec show <id>` to view change details.
- Follow OpenSpec delta format for spec modifications.

Let me know what you'd like to build!
EOF
}

# Generate openspec-apply prompt
generate_github_copilot_apply() {
    local output_dir="$1"
    
    cat > "$output_dir/openspec-apply" << 'EOF'
# OpenSpec: Implement Change

I'll help you implement an approved OpenSpec change. Please provide:

1. **Change ID**: Which change directory in `openspec/changes/` should I implement?

Once you specify the change, I will:
1. Read the proposal.md, tasks.md, and any spec deltas
2. Work through the tasks sequentially
3. Update the task checklist as I complete each item
4. Keep the implementation focused on the approved scope

## Guardrails
- Favor straightforward, minimal implementations first and add complexity only when it is requested or clearly required.
- Keep changes tightly scoped to the requested outcome.
- Refer to `openspec/AGENTS.md` (located inside `openspec/` directory) if you need additional OpenSpec conventions or clarifications.

## Steps
Track these steps as TODOs and complete them one by one:
1. Read `changes/<id>/proposal.md`, `design.md` (if present), and `tasks.md` to confirm scope and acceptance criteria.
2. Work through the tasks sequentially, keeping edits minimal and focused on the requested change.
3. Confirm completion before updating statuses—make sure every item in `tasks.md` is finished.
4. Update the checklist after all work is done so each task is marked `- [x]` and reflects reality.
5. Reference `openspec list` or `openspec show <item>` when additional context is required.

## References
- Use `openspec show <id> --json --deltas-only` if you need additional context from the proposal while implementing.

Which change would you like me to implement?
EOF
}

# Generate openspec-archive prompt
generate_github_copilot_archive() {
    local output_dir="$1"
    
    cat > "$output_dir/openspec-archive" << 'EOF'
# OpenSpec: Archive Change

I'll help you archive a completed OpenSpec change. Please provide:

1. **Change ID**: Which change directory in `openspec/changes/` should I archive?

Once you specify the change, I will:
1. Verify all tasks are marked complete
2. Run the archive command to move the change to `changes/archive/`
3. Confirm spec deltas have been merged into the main specs
4. Verify the change is no longer in the active list

## Guardrails
- Favor straightforward, minimal implementations first and add complexity only when it is requested or clearly required.
- Keep changes tightly scoped to the requested outcome.
- Refer to `openspec/AGENTS.md` (located inside `openspec/` directory) if you need additional OpenSpec conventions or clarifications.

## Steps
Track these steps as TODOs and complete them one by one:
1. Verify the specified change exists in `openspec/changes/`.
2. Confirm all tasks in `tasks.md` are marked complete.
3. Run `openspec archive <id>` to move the change to `changes/archive/`.
4. Verify that spec deltas have been merged into the main specs.
5. Confirm the archived change is no longer in the active changes list.

## References
- Use `openspec list` to see active changes.
- Use `openspec show <id>` to view change details.
- After archiving, the change will be in `openspec/changes/archive/`.

Which change would you like me to archive?
EOF
}