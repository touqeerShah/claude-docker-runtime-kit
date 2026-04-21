# Hooks

Hooks enforce project rules before or after Claude actions.

## Expected hooks

- `project_bootstrap.sh`
- `resolve_packaging.sh`
- `enforce_container_exec.sh`
- `sync_runtime_state.sh`

---

## `project_bootstrap.sh`

Purpose:

- make sure deterministic cache exists
- refresh project facts when needed
- ensure draft plan prerequisites are present

Typical responsibilities:

- bootstrap if cache is missing
- refresh project facts if needed
- ensure cache files exist before packaging work

---

## `resolve_packaging.sh`

Purpose:

- resolve a request into an active plan before Docker artifact generation

Typical responsibilities:

- run `plan-packaging` if needed
- run `resolve-packaging --request ...`
- make sure `resolved_plan` exists before generation

---

## `enforce_container_exec.sh`

Purpose:

- stop host-side runtime drift

Typical behavior:

- inspect attempted commands
- block host-side project runtime commands
- tell Claude to use:
  - runtime MCP
  - wrapper scripts
  - project containers

This is especially important for:
- tests
- builds
- migrations
- dev server commands
- runtime verification

---

## `sync_runtime_state.sh`

Purpose:

- update runtime state after edits

Typical behavior:

- detect files that imply:
  - no action
  - restart
  - rebuild
- write `.claude/cache/runtime_state.json`

Common rebuild triggers:
- `Dockerfile`
- lockfiles
- dependency manifests
- system package changes

Common restart triggers:
- runtime config changes
- startup config changes
- process manager changes

---

## Suggested hook policy

Hooks should enforce behavior, not replace the planner/resolver architecture.

The recommended order is:

1. bootstrap
2. plan/resolve
3. block bad host execution
4. sync runtime state after edits

---

## Testing hooks

Verify:

- host runtime commands are blocked
- runtime state updates correctly
- packaging resolves before generation
- cache recovers cleanly when missing
