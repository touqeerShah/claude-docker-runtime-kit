# Claude Docker Runtime Kit

<p align="center">
  <img src="./public/kit.png" alt="Claude Docker Runtime Kit" width="100%" />
</p>
A reusable Docker-first workflow kit for Claude Code.

It helps teams run Claude against real projects without letting normal runtime work spill onto the host machine.

## What it provides

- deterministic project detection
- draft packaging planner
- resolver-owned activation
- Docker packaging generation from `resolved_plan`
- runtime MCP for container execution
- `app` vs `task-runner` routing
- scratch-container support for one-off experiments
- runtime-state-aware reruns
- hooks, skills, and subagents for Claude Code
- observable execution through logs and output artifacts

## Core idea

- Claude edits files in the real workspace
- project execution runs inside containers
- risky or isolated project execution goes through `task-runner`
- non-project experiments go through a scratch container
- runtime effects are observable through mounted output dirs or runtime MCP tools

## Who this is for

- teams using Claude Code with Docker
- Next.js, Node.js, and Python projects first
- projects that want container-first execution instead of host pollution
- people who want structured planning plus structured runtime control

## Main features

### Packaging foundation
- repo detection
- target selection
- capability-aware draft plan
- stale-plan guard
- request lifecycle
- resolver-owned active plan
- image selection flow
- artifact generation only from `resolved_plan`

### Runtime layer
- `app` container execution
- `task-runner` container execution
- scratch-container execution for one-off demos
- wrapper scripts for repeatable commands
- mounted output dirs for logs/results/output
- runtime state tracking
- post-change validation when feasible

## Repository layout

```text
claude-docker-runtime-kit/
├─ README.md
├─ ROADMAP.md
├─ CHANGELOG.md
├─ LICENSE
├─ ARCHITECTURE.md
├─ docs/
├─ kit/
│  ├─ claude/
│  ├─ docker/
│  └─ templates/
├─ mcp/
│  └─ docker-runtime-server/
├─ scripts/
│  ├─ install.sh
│  ├─ install.py
│  └─ doctor.sh
├─ examples/
└─ tests/
```

## Install

### Shell installer
```bash
bash scripts/install.sh /path/to/project
```

### Python installer
```bash
python3 scripts/install.py /path/to/project
```

### Run environment checks
```bash
bash scripts/doctor.sh /path/to/project
```

## Expected target project structure after install

The installer creates or merges:

- `.claude/skills/...`
- `.claude/hooks/...`
- `.claude/agents/...`
- `.claude/tools/...`
- `docker/commands/...`
- `CLAUDE.md`
- `ARCHITECTURE.md`
- `.docker-data/...`

## Runtime execution model

### Project-related execution
Use project containers:
- `app`
- `task-runner`

Examples:
- build the app
- run project tests
- run migrations
- debug project behavior

### Non-project experiments
Use scratch containers.

Examples:
- install a library and show a tiny example
- test a package unrelated to the repo
- run a one-off proof of concept

## Current status

This project is in early release form.
The architecture and policy model are strong, but some pieces may still be evolving:

- example coverage
- test coverage
- scratch execution ergonomics
- installer polish
- broader framework support

See `ROADMAP.md` and `CHANGELOG.md`.

## First release goals

- standalone public toolkit repo
- reusable detector / planner / resolver modules
- runtime MCP with project execution support
- hooks and wrapper scripts
- one example Node project
- one example Python project
- starter docs and bootstrap scripts

## License

MIT. See `LICENSE`.
