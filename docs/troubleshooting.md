# Troubleshooting

## `ImportError` for detector modules

Example:
- `cannot import name 'build_packaging_plan'`

Check that the files on disk match the intended ownership:

### `packaging_planner.py`
Should contain:
- `select_target`
- `build_packaging_plan`

### `plan_resolver.py`
Should contain:
- `resolve_from_request`

If code was pasted into the wrong file, fix the file placement first.

Also clear stale Python caches:

```bash
find .claude/tools -type d -name "__pycache__" -exec rm -rf {} +
find .claude/tools -name "*.pyc" -delete
```

---

## Claude edited code but did not validate it

This usually means the request was treated as a plain file edit.

Check:
- whether your policy requires post-change validation
- whether the edit was application code
- whether runtime validation was feasible
- whether hooks or skill enforcement are active

If you want stronger behavior, make sure:
- `CLAUDE.md`
- `dockerize_project/SKILL.md`

both include post-change validation language.

---

## Runtime execution happened on host

Check:
- `enforce_container_exec.sh`
- runtime MCP registration
- actual hook wiring
- whether Claude is reading the intended `CLAUDE.md`

---

## Scratch test ran in project container

Check:
- `supports_scratch_container` in planner output
- `scratch_base_image` in defaults
- resolver scratch detection logic
- runtime MCP has `exec_scratch`
- actual tool names match resolver output

---

## Compose files not generated

Check:
- `resolved_plan.artifacts_to_generate`
- whether compose support is true
- whether enabled modes include:
  - `live-bind`
  - `rebuild-image`

Remember:
- support alone does not activate files
- only `resolved_plan` drives generation

---

## Logs or output are missing

Check:
- `.docker-data/logs`
- `.docker-data/test-results`
- `.docker-data/command-output`

Also check:
- wrapper script behavior
- compose mounts
- runtime MCP output tools
- whether observation was actually enabled in the resolved plan

---

## Runtime rerun ignored rebuild requirement

Check:
- `.claude/cache/runtime_state.json`
- whether the agent read it before rerun
- whether rebuild logic is wired into runtime flow

---

## MCP tool names do not match docs

If the MCP server name changes, update:
- resolver runtime tool references
- `CLAUDE.md`
- skill docs
- runtime-mcp documentation

The configured tool names and the docs must match.

---

## Install script copied files but things still do not work

Run:

```bash
bash scripts/doctor.sh /path/to/project
```

Check:
- Docker installed and daemon reachable
- required directories exist
- hook scripts are executable
- wrapper scripts are executable
- core docs are present
