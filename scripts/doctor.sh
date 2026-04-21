#!/usr/bin/env bash
set -euo pipefail

TARGET_ROOT="${1:-$(pwd)}"
FAILURES=0
WARNINGS=0

check_cmd() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    echo "[ok] command available: ${name}"
  else
    echo "[missing] command not found: ${name}"
    FAILURES=$((FAILURES + 1))
  fi
}

check_path() {
  local path="$1"
  if [[ -e "${TARGET_ROOT}/${path}" ]]; then
    echo "[ok] found: ${path}"
  else
    echo "[missing] ${path}"
    FAILURES=$((FAILURES + 1))
  fi
}

warn_missing_optional() {
  local path="$1"
  if [[ -e "${TARGET_ROOT}/${path}" ]]; then
    echo "[ok] found: ${path}"
  else
    echo "[warning] missing optional file: ${path}"
    WARNINGS=$((WARNINGS + 1))
  fi
}

check_executable() {
  local path="$1"
  local full="${TARGET_ROOT}/${path}"
  if [[ -f "${full}" ]]; then
    if [[ -x "${full}" ]]; then
      echo "[ok] executable: ${path}"
    else
      echo "[warning] not executable: ${path}"
      WARNINGS=$((WARNINGS + 1))
    fi
  fi
}

echo "Checking environment for Claude Docker Runtime Kit"
echo "Target root: ${TARGET_ROOT}"
echo

echo "Commands"
check_cmd docker
check_cmd python3
check_cmd node
check_cmd claude

if command -v docker >/dev/null 2>&1; then
  if docker info >/dev/null 2>&1; then
    echo "[ok] docker daemon reachable"
  else
    echo "[missing] docker command exists but daemon is not reachable"
    FAILURES=$((FAILURES + 1))
  fi
fi

echo
echo "Expected files"
check_path "CLAUDE.md"
check_path "ARCHITECTURE.md"
check_path ".claude"
check_path ".claude/cache"
check_path ".docker-data/logs"
check_path ".docker-data/test-results"
check_path ".docker-data/command-output"

echo
echo "Suggested optional paths"
for p in \
  ".claude/skills/dockerize_project/SKILL.md" \
  ".claude/hooks/project_bootstrap.sh" \
  ".claude/hooks/resolve_packaging.sh" \
  ".claude/hooks/enforce_container_exec.sh" \
  ".claude/hooks/sync_runtime_state.sh" \
  ".claude/agents/container-exec.md" \
  "docker/commands/run-in-container.sh" \
  "docker/commands/test-in-container.sh" \
  "docker/commands/logs.sh" \
  "docker/commands/run-in-task-runner.sh" \
  "docker/commands/exec-in-task-runner.sh" \
  "mcp/docker-runtime-server/dist/index.js"
do
  warn_missing_optional "${p}"
done

echo
echo "Permissions"
for p in \
  ".claude/hooks/project_bootstrap.sh" \
  ".claude/hooks/resolve_packaging.sh" \
  ".claude/hooks/enforce_container_exec.sh" \
  ".claude/hooks/sync_runtime_state.sh" \
  "docker/commands/run-in-container.sh" \
  "docker/commands/test-in-container.sh" \
  "docker/commands/logs.sh" \
  "docker/commands/run-in-task-runner.sh" \
  "docker/commands/exec-in-task-runner.sh"
do
  check_executable "${p}"
done

echo
echo "Claude MCP registration"
if command -v claude >/dev/null 2>&1; then
  if MCP_LIST="$(claude mcp list 2>/dev/null)"; then
    echo "[ok] claude mcp list executed"

    if echo "${MCP_LIST}" | grep -q "^docker-hub:"; then
      echo "[ok] MCP registered: docker-hub"
    else
      echo "[warning] MCP not registered: docker-hub"
      WARNINGS=$((WARNINGS + 1))
    fi

    if echo "${MCP_LIST}" | grep -q "^docker-runtime:"; then
      echo "[ok] MCP registered: docker-runtime"
    else
      echo "[warning] MCP not registered: docker-runtime"
      WARNINGS=$((WARNINGS + 1))
    fi

    echo
    echo "Current MCP list:"
    echo "${MCP_LIST}"
  else
    echo "[warning] unable to run 'claude mcp list'"
    WARNINGS=$((WARNINGS + 1))
  fi
fi

echo
echo "Runtime state"
if [[ -f "${TARGET_ROOT}/.claude/cache/runtime_state.json" ]]; then
  echo "[ok] found: .claude/cache/runtime_state.json"
  python3 - <<'PY' "${TARGET_ROOT}/.claude/cache/runtime_state.json" || true
import json, sys
path = sys.argv[1]
try:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
    mode = data.get("mode")
    rebuild = data.get("rebuild_required")
    restart = data.get("restart_required")
    reasons = data.get("reasons", [])
    print(f"[info] runtime_state mode={mode} rebuild_required={rebuild} restart_required={restart}")
    if reasons:
        print(f"[info] runtime_state reasons={reasons}")
except Exception as e:
    print(f"[warning] could not parse runtime_state.json: {e}")
PY
else
  echo "[warning] missing: .claude/cache/runtime_state.json"
  WARNINGS=$((WARNINGS + 1))
fi

echo
echo "Recommended MCP add commands"
echo "docker-hub:"
echo "  claude mcp add --transport stdio docker-hub -- \\"
echo "    node /absolute/path/to/hub-mcp/dist/index.js --transport=stdio"
echo
echo "docker-runtime:"
echo "  claude mcp add --transport stdio docker-runtime -- \\"
echo "    node ${TARGET_ROOT}/mcp/docker-runtime-server/dist/index.js"

echo
if [[ ${FAILURES} -eq 0 ]]; then
  echo "Doctor check passed with ${WARNINGS} warning(s)."
else
  echo "Doctor check completed with ${FAILURES} failure(s) and ${WARNINGS} warning(s)."
  exit 1
fi
