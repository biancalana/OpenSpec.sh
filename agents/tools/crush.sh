#!/bin/bash
# Crush Tool Configurator

# Logging functions (fallback if not already defined)
if ! command -v log_info >/dev/null 2>&1; then
    log_info() { echo "[INFO] $*"; }
    log_success() { echo "[SUCCESS] $*"; }
    log_warning() { echo "[WARNING] $*"; }
    log_error() { echo "[ERROR] $*" >&2; }
fi

# Configure Crush for OpenSpec
configure_crush() {
    local target_dir="$1"
    
    log_info "Configuring Crush integration..."
    
    # Create .crush directory structure
    local crush_dir="$target_dir/.crush"
    local commands_dir="$crush_dir/commands"
    local openspec_dir="$commands_dir/openspec"
    
    mkdir -p "$openspec_dir"
    
    # Generate slash commands
    generate_crush_proposal "$openspec_dir"
    generate_crush_apply "$openspec_dir"
    generate_crush_archive "$openspec_dir"
    
    log_success "Crush integration configured"
}

# Generate proposal.md slash command
generate_crush_proposal() {
    local output_dir="$1"
    
    cat > "$output_dir/proposal.md" << 'EOF'
---
name: OpenSpec: Proposal
description: Scaffold a new OpenSpec change and validate strictly.
category: OpenSpec
tags: [openspec, change]
---
<!-- OPENSPEC:START -->
**Guardrails**
- Favor straightforward, minimal implementations first and add complexity only when it is requested or clearly required.
- Keep changes tightly scoped to the requested outcome.
- Refer to `openspec/AGENTS.md` (located inside `openspec/` directory—run `ls openspec` or `openspec update` if you don't see it) if you need additional OpenSpec conventions or clarifications.

**Steps**
Track these steps as TODOs and complete them one by one.
1. Read `openspec/project.md` to understand the project context.
2. Ask the user for the feature or change they want to implement.
3. Create a new change directory in `openspec/changes/` with the feature name.
4. Generate `proposal.md`, `tasks.md`, and spec deltas in the change directory.
5. Validate the change structure with `openspec validate <change-name>`.
6. Present the created change to the user for review.

**Reference**
- Use `openspec list` to see existing changes.
- Use `openspec show <id>` to view change details.
- Follow OpenSpec delta format for spec modifications.
<!-- OPENSPEC:END -->

# OpenSpec: Create Change Proposal

I'll help you create a new OpenSpec change proposal. Please provide:

1. **Feature/Change Name**: What would you like to implement?
2. **Brief Description**: What problem does this solve?
3. **Requirements**: Any specific requirements or constraints?

Once you provide this information, I'll create a properly structured OpenSpec change with:
- A detailed proposal.md
- A task breakdown in tasks.md
- Appropriate spec deltas for changes

Let me know what you'd like to build!
EOF
}

# Generate apply.md slash command
generate_crush_apply() {
    local output_dir="$1"
    
    cat > "$output_dir/apply.md" << 'EOF'
---
name: OpenSpec: Apply
description: Implement an approved OpenSpec change and keep tasks in sync.
category: OpenSpec
tags: [openspec, apply]
---
<!-- OPENSPEC:START -->
**Guardrails**
- Favor straightforward, minimal implementations first and add complexity only when it is requested or clearly required.
- Keep changes tightly scoped to the requested outcome.
- Refer to `openspec/AGENTS.md` (located inside `openspec/` directory—run `ls openspec` or `openspec update` if you don't see it) if you need additional OpenSpec conventions or clarifications.

**Steps**
Track these steps as TODOs and complete them one by one.
1. Read `changes/<id>/proposal.md`, `design.md` (if present), and `tasks.md` to confirm scope and acceptance criteria.
2. Work through tasks sequentially, keeping edits minimal and focused on the requested change.
3. Confirm completion before updating statuses—make sure every item in `tasks.md` is finished.
4. Update the checklist after all work is done so each task is marked `- [x]` and reflects reality.
5. Reference `openspec list` or `openspec show <item>` when additional context is required.

**Reference**
- Use `openspec show <id> --json --deltas-only` if you need additional context from the proposal while implementing.
<!-- OPENSPEC:END -->

# OpenSpec: Implement Change

I'll help you implement an approved OpenSpec change. Please provide:

1. **Change ID**: Which change directory in `openspec/changes/` should I implement?

Once you specify the change, I will:
1. Read the proposal.md, tasks.md, and any spec deltas
2. Work through the tasks sequentially
3. Update the task checklist as I complete each item
4. Keep the implementation focused on the approved scope

Which change would you like me to implement?
EOF
}

# Generate archive.md slash command
generate_crush_archive() {
    local output_dir="$1"
    
    cat > "$output_dir/archive.md" << 'EOF'
---
name: OpenSpec: Archive
description: Archive a deployed OpenSpec change and update specs.
category: OpenSpec
tags: [openspec, archive]
---
<!-- OPENSPEC:START -->
**Guardrails**
- Favor straightforward, minimal implementations first and add complexity only when it is requested or clearly required.
- Keep changes tightly scoped to the requested outcome.
- Refer to `openspec/AGENTS.md` (located inside `openspec/` directory—run `ls openspec` or `openspec update` if you don't see it) if you need additional OpenSpec conventions or clarifications.

**Steps**
Track these steps as TODOs and complete them one by one.
1. Verify the specified change exists in `openspec/changes/`.
2. Confirm all tasks in `tasks.md` are marked complete.
3. Run `openspec archive <id>` to move the change to `changes/archive/`.
4. Verify that spec deltas have been merged into the main specs.
5. Confirm the archived change is no longer in the active changes list.

**Reference**
- Use `openspec list` to see active changes.
- Use `openspec show <id>` to view change details.
- After archiving, the change will be in `openspec/changes/archive/`.
<!-- OPENSPEC:END -->

# OpenSpec: Archive Change

I'll help you archive a completed OpenSpec change. Please provide:

1. **Change ID**: Which change directory in `openspec/changes/` should I archive?

Once you specify the change, I will:
1. Verify all tasks are marked complete
2. Run the archive command to move the change to `changes/archive/`
3. Confirm spec deltas have been merged into the main specs
4. Verify the change is no longer in the active list

Which change would you like me to archive?
EOF
}