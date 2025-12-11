# AI Tool Integration: Crush and GitHub Copilot for OpenSpec.sh

## Summary
Implement AI tool integration and slash command generation for Crush and GitHub Copilot in the POSIX bash implementation of OpenSpec, enabling seamless integration with these two popular AI assistants while maintaining compatibility with the Node.js version's file structure and conventions.

## Problem Statement
The current POSIX implementation lacks AI integration features available in the Node.js version, limiting its utility for teams that use Crush and GitHub Copilot in their development workflow. Users need:
- Native slash commands for these AI tools
- Proper configuration files in the expected locations
- Compatibility with existing OpenSpec workflows
- Same directory structure and file formats as the Node.js version

## Proposed Solution
Implement focused AI tool integration for Crush and GitHub Copilot:

1. **Crush Integration**
   - Generate `.crush/commands/openspec/` directory structure
   - Create proposal.md, apply.md, and archive.md slash commands
   - Include proper frontmatter and command content

2. **GitHub Copilot Integration**
   - Generate `.github/prompts/` directory structure
   - Create openspec-proposal, openspec-apply, and openspec-archive prompts
   - Follow Copilot's prompt format conventions

3. **Template System**
   - Create template files for each AI tool
   - Generate configuration files using POSIX shell utilities
   - Maintain compatibility with Node.js version output

## Key Features

### 1. Crush Integration
Generate three slash commands in `.crush/commands/openspec/`:
- `proposal.md` - Create new OpenSpec changes
- `apply.md` - Implement approved changes  
- `archive.md` - Archive completed changes

### 2. GitHub Copilot Integration
Generate three prompts in `.github/prompts/`:
- `openspec-proposal` - Create new OpenSpec changes
- `openspec-apply` - Implement approved changes
- `openspec-archive` - Archive completed changes

### 3. New Commands
- `openspec init [--tools <list>]` - Initialize with AI tool configuration
- `openspec update` - Refresh AI tool configurations

## Implementation Details

### File Structure
```
openspec/
├── specs/                     # Current specifications
├── changes/                    # Change proposals
├── AGENTS.md                   # AI instructions (managed)
├── project.md                  # Project context
└── ai/                        # New AI integration directory
    ├── tools/                  # AI tool configurators
    │   ├── crush.sh           # Crush integration
    │   └── github-copilot.sh  # GitHub Copilot integration
    ├── templates/              # Slash command templates
    │   ├── crush/             # Crush templates
    │   └── github-copilot/    # GitHub Copilot templates
    └── registry.sh            # Tool registry
```

### Technical Approach
- Template-based file generation using shell parameter expansion
- POSIX-compliant file operations for all AI tools
- Simple detection scripts for identifying AI tools
- Compatibility with Node.js version output format
- No external dependencies beyond standard Unix utilities

### Crush Implementation
Generate `.crush/commands/openspec/proposal.md`:
```markdown
---
name: OpenSpec: Proposal
description: Scaffold a new OpenSpec change and validate strictly.
category: OpenSpec
tags: [openspec, change]
---

# OpenSpec Proposal

Generate a new OpenSpec change proposal with proper structure...
```

### GitHub Copilot Implementation
Generate `.github/prompts/openspec-proposal`:
```
# OpenSpec: Create Change Proposal

Generate a new OpenSpec change proposal with proper structure...
```

## Compatibility with Node.js Version

### File Format Compatibility
- Generated files match Node.js version exactly
- Same directory structures and naming conventions
- Identical frontmatter and metadata formats
- Compatible AGENTS.md format with managed sections

### Command Compatibility
- Same command names and options where applicable
- Identical output format for generated files
- Compatible directory structure for AI tools
- Same slash command naming conventions

## Testing Plan
1. Verify Crush slash command generation matches Node.js output
2. Test GitHub Copilot prompt generation matches Node.js output
3. Validate directory structure compatibility
4. Test `openspec init` with AI tool selection
5. Ensure POSIX compliance across different shells
6. Verify backward compatibility with existing commands

## Success Criteria
- Generated Crush files match Node.js version exactly
- Generated GitHub Copilot files match Node.js version exactly
- Users can select tools during `openspec init`
- Implementation remains POSIX compliant
- No external dependencies are introduced
- Direct migration path from Node.js version

## Limitations
- Basic AI tool detection (no runtime integration)
- Template-based generation only (no dynamic prompts)
- Manual tool selection vs interactive prompts
- Simple template system vs advanced prompt engineering

## Prioritization
1. **P0**: Crush integration (proposal, apply, archive slash commands)
2. **P0**: GitHub Copilot integration (proposal, apply, archive prompts)
3. **P1**: Template system implementation
4. **P1**: Tool selection in `openspec init`
5. **P2**: AGENTS.md generation for these tools