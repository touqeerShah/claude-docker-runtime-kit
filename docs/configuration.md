# Configuration

This toolkit is configured through a mix of repo files, cache, hooks, and MCP server wiring.

## Main configuration files

### `CLAUDE.md`

Defines:

- container-first execution policy
- cache-first behavior
- runtime routing rules
- image MCP vs runtime MCP split
- runtime-state awareness
- post-change validation behavior

### `ARCHITECTURE.md`

Defines:

- architecture
- ownership rules
- schema semantics
- lifecycle
- derivation rules
- runtime model

### `.claude/skills/dockerize_project/SKILL.md`

Defines the orchestration flow Claude should use for Docker packaging work.

---

## Cache files

Important files:

- `.claude/cache/project_facts.json`
- `.claude/cache/packaging_plan.json`
- `.claude/cache/image_selection_report.json`
- `.claude/cache/runtime_state.json`

### Rule

`resolved_plan` is the only source of truth for actual artifact generation.

---

## Runtime MCP configuration

The runtime MCP server name matters.

Examples:
- `docker-runtime`
- another custom name you register locally

Your policy files and actual MCP registration should agree.

If the runtime tool names differ from the docs, update the docs or resolver output to match reality.

---

## Scratch execution configuration

Scratch execution is controlled by planner/resolver support, for example:

- `supports_scratch_container`
- `scratch_base_image`

Typical scratch base images:
- `python:3.12-slim`
- `node:20-bookworm-slim`

---

## Compose modes

Supported modes typically include:

- `live-bind`
- `rebuild-image`

These are support flags first, and active modes only when resolver enables them.

---

## Output paths

Standard host-visible output dirs:

- `.docker-data/logs`
- `.docker-data/test-results`
- `.docker-data/command-output`

These should be mounted or otherwise made visible when observation is required.

---

## Updating configuration

When you change:

- packaging rules
- resolver logic
- runtime MCP tool names
- hooks
- wrapper scripts

make sure you update:
- `CLAUDE.md`
- `ARCHITECTURE.md`
- `dockerize_project/SKILL.md`

Keep the three aligned.
