#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_ROOT="${KIT_ROOT}/kit"
TARGET_ROOT="${1:-$(pwd)}"

if [[ ! -d "${SOURCE_ROOT}" ]]; then
  echo "Error: kit source directory not found at ${SOURCE_ROOT}" >&2
  echo "Expected structure: <repo>/kit/claude, <repo>/kit/docker, <repo>/kit/templates" >&2
  exit 1
fi

echo "Installing Claude Docker Runtime Kit into: ${TARGET_ROOT}"
mkdir -p "${TARGET_ROOT}"

copy_if_exists() {
  local src="$1"
  local dest="$2"

  if [[ -e "${src}" ]]; then
    mkdir -p "$(dirname "${dest}")"
    cp -R "${src}" "${dest}"
    echo "Copied: ${src} -> ${dest}"
  else
    echo "Skipped missing: ${src}"
  fi
}

merge_dir() {
  local src="$1"
  local dest="$2"

  if [[ -d "${src}" ]]; then
    mkdir -p "${dest}"
    cp -R "${src}/." "${dest}/"
    echo "Merged: ${src} -> ${dest}"
  else
    echo "Skipped missing directory: ${src}"
  fi
}

merge_dir "${SOURCE_ROOT}/claude" "${TARGET_ROOT}/.claude"
merge_dir "${SOURCE_ROOT}/docker" "${TARGET_ROOT}/docker"

copy_if_exists "${SOURCE_ROOT}/templates/CLAUDE.md" "${TARGET_ROOT}/CLAUDE.md"
copy_if_exists "${SOURCE_ROOT}/templates/ARCHITECTURE.md" "${TARGET_ROOT}/ARCHITECTURE.md"

mkdir -p   "${TARGET_ROOT}/.claude/cache"   "${TARGET_ROOT}/.docker-data/logs"   "${TARGET_ROOT}/.docker-data/test-results"   "${TARGET_ROOT}/.docker-data/command-output"

if [[ -d "${TARGET_ROOT}/.claude/hooks" ]]; then
  find "${TARGET_ROOT}/.claude/hooks" -type f -name "*.sh" -exec chmod +x {} \;
fi

if [[ -d "${TARGET_ROOT}/docker/commands" ]]; then
  find "${TARGET_ROOT}/docker/commands" -type f -name "*.sh" -exec chmod +x {} \;
fi

if [[ ! -f "${TARGET_ROOT}/.claude/cache/runtime_state.json" ]]; then
  cat > "${TARGET_ROOT}/.claude/cache/runtime_state.json" <<'JSON'
{
  "mode": "live-bind",
  "rebuild_required": false,
  "restart_required": false,
  "reasons": []
}
JSON
  echo "Created: ${TARGET_ROOT}/.claude/cache/runtime_state.json"
fi

echo
echo "Install complete."
echo "Next steps:"
echo "  1. Review ${TARGET_ROOT}/CLAUDE.md"
echo "  2. Review ${TARGET_ROOT}/ARCHITECTURE.md"
echo "  3. Configure your runtime MCP server name to match the files you installed"
echo "  4. Run scripts/doctor.sh or python scripts/install.py --doctor if available"
