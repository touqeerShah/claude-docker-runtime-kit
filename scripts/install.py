#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import os
import shutil
import stat
import subprocess
import sys
from pathlib import Path


def merge_tree(src: Path, dest: Path) -> None:
    if not src.exists():
        print(f"Skipped missing directory: {src}")
        return

    for item in src.rglob("*"):
        relative = item.relative_to(src)
        target = dest / relative
        if item.is_dir():
            target.mkdir(parents=True, exist_ok=True)
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(item, target)
            print(f"Copied: {item} -> {target}")


def chmod_scripts(root: Path, pattern_root: str) -> None:
    path = root / pattern_root
    if not path.exists():
        return

    for item in path.rglob("*.sh"):
        mode = item.stat().st_mode
        item.chmod(mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
        print(f"Made executable: {item}")


def ensure_runtime_state(target_root: Path) -> None:
    runtime_state = target_root / ".claude" / "cache" / "runtime_state.json"
    if runtime_state.exists():
        return

    runtime_state.parent.mkdir(parents=True, exist_ok=True)
    runtime_state.write_text(
        json.dumps(
            {
                "mode": "live-bind",
                "rebuild_required": False,
                "restart_required": False,
                "reasons": [],
            },
            indent=2,
        ) + "\n",
        encoding="utf-8",
    )
    print(f"Created: {runtime_state}")


def install(kit_root: Path, target_root: Path) -> int:
    source_root = kit_root / "kit"
    if not source_root.exists():
        print(f"Error: kit source directory not found at {source_root}", file=sys.stderr)
        return 1

    print(f"Installing Claude Docker Runtime Kit into: {target_root}")
    target_root.mkdir(parents=True, exist_ok=True)

    merge_tree(source_root / "claude", target_root / ".claude")
    merge_tree(source_root / "docker", target_root / "docker")

    templates = source_root / "templates"
    for filename in ("CLAUDE.md", "ARCHITECTURE.md"):
        src = templates / filename
        dst = target_root / filename
        if src.exists():
            shutil.copy2(src, dst)
            print(f"Copied: {src} -> {dst}")
        else:
            print(f"Skipped missing: {src}")

    for directory in (
        target_root / ".claude" / "cache",
        target_root / ".docker-data" / "logs",
        target_root / ".docker-data" / "test-results",
        target_root / ".docker-data" / "command-output",
    ):
        directory.mkdir(parents=True, exist_ok=True)
        print(f"Ensured: {directory}")

    chmod_scripts(target_root, ".claude/hooks")
    chmod_scripts(target_root, "docker/commands")
    ensure_runtime_state(target_root)

    print("\nInstall complete.")
    print("Next steps:")
    print(f"  1. Review {target_root / 'CLAUDE.md'}")
    print(f"  2. Review {target_root / 'ARCHITECTURE.md'}")
    print("  3. Configure your runtime MCP server name to match the installed files")
    print("  4. Run doctor.sh to validate the local environment")
    return 0


def run_doctor(kit_root: Path, target_root: Path) -> int:
    doctor = kit_root / "scripts" / "doctor.sh"
    if not doctor.exists():
        print(f"doctor.sh not found at {doctor}", file=sys.stderr)
        return 1
    return subprocess.call(["bash", str(doctor), str(target_root)])


def main() -> int:
    parser = argparse.ArgumentParser(description="Install Claude Docker Runtime Kit into a project.")
    parser.add_argument(
        "target",
        nargs="?",
        default=os.getcwd(),
        help="Target project root. Defaults to the current directory.",
    )
    parser.add_argument(
        "--doctor",
        action="store_true",
        help="Run doctor.sh after installation.",
    )
    args = parser.parse_args()

    script_dir = Path(__file__).resolve().parent
    kit_root = script_dir.parent
    target_root = Path(args.target).resolve()

    result = install(kit_root, target_root)
    if result != 0:
        return result

    if args.doctor:
        return run_doctor(kit_root, target_root)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
