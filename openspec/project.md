# Project Context

## Purpose
OpenSpec.sh is a minimal POSIX bash implementation of the OpenSpec CLI tool, designed to provide spec-driven development functionality in environments without Node.js. It enables teams to manage specifications and change proposals using only standard Unix utilities, maintaining compatibility across Linux, macOS, BSD, and WSL systems.

## Tech Stack
- POSIX Shell (/bin/sh compatible)
- Standard Unix utilities (find, mkdir, grep, sed, cat, echo)
- Shell script (no external dependencies)

## Project Conventions

### Code Style
- Strict POSIX compliance (no bash-specific extensions)
- Use `set -euo pipefail` for error handling
- Functions use snake_case naming convention
- Constants use UPPER_CASE with readonly declaration
- Consistent 4-space indentation
- Simple exit codes for error handling instead of complex error objects

### Architecture Patterns
- Single-file CLI implementation for simplicity and portability
- Directory-based organization for specs and changes
- Template-based file creation for project initialization
- Function-based modular structure within the single script
- Basic validation through existence checks rather than schema validation

### Testing Strategy
- Manual testing through example workflows
- Syntax validation using shellcheck
- Cross-platform compatibility testing on Unix-like systems
- Basic functional testing of init, list, validate, and archive commands

### Git Workflow
- Main branch for stable releases
- Feature branches for new functionality
- Semantic versioning (currently v0.16.0)
- Commit messages should follow conventional format
- Tags for releases

## Domain Context
OpenSpec is a spec-driven development tool that helps teams:
- Create and manage project specifications
- Propose and track changes through a structured workflow
- Archive completed changes and merge specifications
- Maintain project context through standardized documentation
- Bridge the gap between planning and implementation

## Important Constraints
- Must maintain POSIX shell compatibility
- No external dependencies beyond standard Unix utilities
- No Node.js runtime required
- Single-file implementation preferred for portability
- Basic text-based interface only (no interactive prompts or spinners)
- No complex validation or schema checking

## External Dependencies
- Standard Unix utilities: find, mkdir, grep, sed, cat, echo
- POSIX-compliant shell (/bin/sh)
