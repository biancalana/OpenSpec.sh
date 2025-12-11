# Delta for OpenSpec.sh Configuration

## ADDED Sections
### Section: Agents Integration
The implementation SHALL support integration with agents coding assistants through slash commands and configuration files.

#### Scenario: Crush Integration
- WHEN openspec init is executed with --tools crush
- THEN .crush/commands/openspec/ directory is created
- AND proposal.md, apply.md, and archive.md files are generated
- AND files contain proper frontmatter and command content

#### Scenario: GitHub Copilot Integration
- WHEN openspec init is executed with --tools github-copilot
- THEN .github/prompts/ directory is created
- AND openspec-proposal, openspec-apply, and openspec-archive files are generated
- AND files follow Copilot prompt format conventions

### Section: Template System
The implementation SHALL use a template system for generating agents files.

#### Scenario: Template Generation
- WHEN generating agents files
- THEN templates are processed using POSIX shell utilities
- AND output matches Node.js version format exactly
- AND no external dependencies are required

### Section: Command Extensions
The implementation SHALL extend existing commands to support agents.

#### Scenario: Enhanced Init Command
- WHEN openspec init is executed with --tools parameter
- THEN selected agents are configured
- AND OpenSpec structure is created
- AND agents files are generated

#### Scenario: Update Command
- WHEN openspec update is executed
- THEN existing agents configurations are refreshed
- AND managed files are updated with latest templates