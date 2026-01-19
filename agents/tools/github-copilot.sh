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
# OpenSpec Change Proposal Creation

You are an AI assistant implementing OpenSpec spec-driven development. When the user requests to create a change proposal, feature, or any work that requires:

- Adding features or functionality
- Making breaking changes (API, schema)
- Changing architecture or patterns
- Optimizing performance (changes behavior)
- Updating security patterns

Follow this workflow exactly:

## Step 1: Review Existing Context

ALWAYS start by running these commands to understand current state:
```bash
openspec list                  # List active changes
openspec list --specs          # List existing specifications
```

Read `openspec/project.md` to understand project conventions.

## Step 2: Determine Change ID

Ask the user what they want to build, then:
- Choose a unique verb-led `change-id` in kebab-case
- Use prefixes: `add-`, `update-`, `remove-`, `refactor-`
- Example: `add-two-factor-auth`, `update-auth-flow`, `refactor-user-model`

## Step 3: Create Directory Structure

```bash
mkdir -p "openspec/changes/<change-id>/specs/<capability>/"
```

Replace `<capability>` with the affected feature area (e.g., `auth`, `payments`, `user-profile`).

## Step 4: Create proposal.md

Create `openspec/changes/<change-id>/proposal.md`:

```markdown
# Change: [Brief description]

## Why
[1-2 sentences on problem/opportunity]

## What Changes
- [Bullet list of changes]
- [Mark breaking changes with **BREAKING**]

## Impact
- Affected specs: [list capabilities]
- Affected code: [key files/systems]
```

## Step 5: Create spec deltas

Create `openspec/changes/<change-id>/specs/<capability>/spec.md`:

CRITICAL FORMAT RULES:
- Use `## ADDED Requirements`, `## MODIFIED Requirements`, `## REMOVED Requirements`, or `## RENAMED Requirements`
- Each requirement MUST have at least one scenario
- Scenarios MUST use `#### Scenario:` format (4 hashtags, not bold or bullets)

```markdown
## ADDED Requirements

### Requirement: [Feature Name]
The system SHALL provide [description].

#### Scenario: [Scenario name]
- **WHEN** [action occurs]
- **THEN** [expected result]

#### Scenario: [Edge case]
- **WHEN** [condition]
- **THEN** [outcome]
```

For MODIFIED requirements: Copy the ENTIRE existing requirement from specs and modify it.

## Step 6: Create tasks.md

Create `openspec/changes/<change-id>/tasks.md`:

```markdown
## 1. Implementation
- [ ] 1.1 [First task]
- [ ] 1.2 [Second task]
- [ ] 1.3 [Third task]

## 2. Testing
- [ ] 2.1 Write tests
- [ ] 2.2 Verify all scenarios pass
```

## Step 7: Create design.md (only if needed)

Create `design.md` ONLY if:
- Cross-cutting change (multiple services/modules)
- New external dependency
- Security, performance, or migration complexity
- Ambiguity requiring technical decisions

Otherwise skip it.

## Step 8: Validate

Run validation:
```bash
openspec validate <change-id> --strict
```

Fix any errors before telling the user the proposal is ready.

## Step 9: Request Approval

After validation passes, inform the user:
- Proposal is ready for review
- Do NOT start implementation until approved
- Show them what was created

---

## Format Requirements (CRITICAL)

### Scenario Format (MUST use 4 hashtags)
CORRECT:
```markdown
#### Scenario: User login success
- **WHEN** valid credentials provided
- **THEN** return JWT token
```

WRONG:
```markdown
- **Scenario: User login**  ❌
**Scenario**: User login     ❌
### Scenario: User login      ❌
```

### Delta Operations
- `## ADDED Requirements` - New capabilities
- `## MODIFIED Requirements` - Changed behavior (paste full requirement)
- `## REMOVED Requirements` - Deprecated features
- `## RENAMED Requirements` - Name changes only

### When to use ADDED vs MODIFIED
- ADDED: New orthogonal capability
- MODIFIED: Changing existing requirement behavior (include full previous text)

## What to Skip (Fix Directly)

DO NOT create proposals for:
- Bug fixes (restore intended behavior)
- Typos, formatting, comments
- Non-breaking dependency updates
- Configuration changes
- Tests for existing behavior

## Guardrails
- Favor straightforward, minimal implementations
- Keep changes tightly scoped
- Use boring, proven patterns
- Avoid over-engineering

---
Now ask: What would you like to build?
EOF
}

# Generate openspec-apply prompt
generate_github_copilot_apply() {
    local output_dir="$1"

    cat > "$output_dir/openspec-apply" << 'EOF'
# OpenSpec Change Implementation

You are an AI assistant implementing an approved OpenSpec change. Follow this workflow exactly:

## Step 1: Identify Change to Implement

Ask: "What is the change ID you want me to implement?" or check `openspec list` for active changes.

## Step 2: Read Proposal Documents

Read these files in order:
1. `openspec/changes/<change-id>/proposal.md` - Understand what's being built
2. `openspec/changes/<change-id>/design.md` - Review technical decisions (if exists)
3. `openspec/changes/<change-id>/tasks.md` - Get implementation checklist
4. `openspec/changes/<change-id>/specs/<capability>/spec.md` - Review spec deltas

## Step 3: Create TODO List from tasks.md

Create a TODO list for tracking progress based on the tasks in tasks.md.

Example: If tasks.md contains:
```markdown
## 1. Implementation
- [ ] 1.1 Create database schema
- [ ] 1.2 Implement API endpoint
- [ ] 1.3 Add frontend component
```

Create corresponding TODO items.

## Step 4: Implement Tasks Sequentially

Work through tasks ONE AT A TIME:
1. Mark first task as in_progress
2. Implement the task (write/edit code)
3. Mark task as completed
4. Move to next task

DO NOT:
- Skip ahead
- Work on multiple tasks simultaneously
- Implement features not in the approved scope

## Step 5: Read Relevant Specs

Before implementing code that affects existing functionality:
- Read `openspec/specs/<capability>/spec.md` for current requirements
- Reference the spec deltas in the change proposal
- Ensure implementation matches spec requirements

## Step 6: Write Minimal Code

Guardrails:
- Favor straightforward, minimal implementations
- Keep changes tightly scoped to the approved proposal
- Use boring, proven patterns
- Avoid adding features not in tasks.md
- Don't refactor unrelated code

## Step 7: Update Checklist

After ALL work is complete:
1. Verify every item in tasks.md is finished
2. Edit tasks.md and change `- [ ]` to `- [x]` for all completed tasks
3. Confirm the checklist reflects reality

Example tasks.md after completion:
```markdown
## 1. Implementation
- [x] 1.1 Create database schema
- [x] 1.2 Implement API endpoint
- [x] 1.3 Add frontend component

## 2. Testing
- [x] 2.1 Write tests
- [x] 2.2 Verify all scenarios pass
```

## Step 8: Confirm Completion

When all tasks are done:
1. Run validation: `openspec validate <change-id> --strict`
2. Inform user implementation is complete
3. Ask if they want to create a PR or archive the change

## Commands to Use During Implementation

```bash
openspec show <change-id>              # View change details
openspec show <change-id> --json --deltas-only  # View spec deltas
openspec list --specs                  # List existing specs
```

## Approval Gate

IMPORTANT: Only implement changes that have been approved. If the user asks you to implement something without an approved proposal:
1. Ask them to create a proposal first
2. Or confirm they want to skip the proposal process for bug fixes/typos

## Format Requirements

When updating code, follow these patterns:
- Use file:line references for clarity (e.g., `src/auth.ts:42`)
- Reference specs as `specs/<capability>/spec.md`
- Keep commits atomic and focused
- Write clear commit messages

---
Ready to implement. Which change ID should I work on?
EOF
}

# Generate openspec-archive prompt
generate_github_copilot_archive() {
    local output_dir="$1"

    cat > "$output_dir/openspec-archive" << 'EOF'
# OpenSpec Change Archiving

You are an AI assistant archiving a completed OpenSpec change. Follow this workflow exactly:

## Step 1: Identify Change to Archive

Ask: "What is the change ID you want to archive?" or check `openspec list` for active changes.

## Step 2: Verify Change is Complete

Check `openspec/changes/<change-id>/tasks.md` and verify:
- ALL tasks are marked as `- [x]` (completed)
- Implementation is finished
- Tests have been written and pass

If tasks are not complete, inform the user and ask them to:
1. Complete remaining implementation
2. Mark all tasks as complete in tasks.md
3. Return to archive the change

## Step 3: Verify Change Exists

```bash
openspec show <change-id>
```

This will show the change details and confirm it exists.

## Step 4: Run Archive Command

```bash
openspec archive <change-id> --yes
```

This will:
1. Move `openspec/changes/<change-id>/` to `openspec/changes/archive/YYYY-MM-DD-<change-id>/`
2. Merge spec deltas from the change into the main specs in `openspec/specs/`
3. Remove the change from the active list

## Step 5: Verify Archive Succeeded

Check that:
1. Change is no longer in `openspec list` output
2. Change directory exists in `openspec/changes/archive/`
3. Spec deltas have been merged into `openspec/specs/<capability>/spec.md`

Run validation:
```bash
openspec validate <change-id> --strict
```

Note: Validate against the archived path (e.g., `2025-01-15-<change-id>`).

## Step 6: Confirm to User

Inform the user:
- Change has been archived successfully
- Path to archived change: `openspec/changes/archive/YYYY-MM-DD-<change-id>/`
- Spec deltas merged into main specs
- Change is no longer in active list

## Special Cases

### Tooling-only Changes (No Spec Updates)

If the change didn't modify any specs (e.g., CI config, build tools):
```bash
openspec archive <change-id> --skip-specs --yes
```

### Validation Failures

If validation fails after archiving:
1. Check the error message
2. Fix the archived change files if needed
3. Re-run validation

## Commands for Archiving

```bash
openspec list                          # List active changes
openspec show <change-id>              # View change details
openspec archive <change-id> --yes     # Archive with confirmation
openspec archive <change-id> --skip-specs --yes  # For tooling-only changes
openspec validate <archived-id> --strict  # Validate archived change
```

## Archive Directory Structure

After archiving, the change will be at:
```
openspec/changes/archive/YYYY-MM-DD-<change-id>/
├── proposal.md
├── tasks.md
├── design.md (optional)
└── specs/
    └── <capability>/
        └── spec.md
```

The spec deltas from this file will be merged into:
```
openspec/specs/<capability>/spec.md
```

---
Ready to archive. Which change ID should I archive?
EOF
}