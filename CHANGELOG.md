# Changelog

All notable changes to this project will be documented in this file.

## [0.1.0] - 2026-04-21

### Added
- initial public project structure
- architecture for packaging foundation plus runtime execution layer
- deterministic detector and draft planner model
- resolver-owned activation model
- stale-plan guard
- request lifecycle model
- image report support vs activation semantics
- runtime MCP design for:
  - compose lifecycle
  - app execution
  - task-runner execution
  - output reading
  - rebuild flow
- wrapper script contract
- host-visible output dir contract
- runtime-state model
- post-change validation policy
- bootstrap scripts:
  - `scripts/install.sh`
  - `scripts/install.py`
  - `scripts/doctor.sh`

### Changed
- packaging model now clearly separates:
  - support
  - defaults
  - activation
- runtime model now clearly separates:
  - project execution
  - isolated project execution
  - scratch execution

### Planned
- `exec_scratch`
- broader examples
- stronger hook enforcement
- better validation behavior in practice
