# Install

This toolkit is intended to be installed into an existing project.

## Requirements

Recommended minimum:

- Docker installed and running
- Python 3 installed
- a project you want to use with Claude Code
- Claude Code / MCP setup on your machine

---

## Quick install

### Shell installer

```bash
bash scripts/install.sh /path/to/project
```

### Python installer

```bash
python3 scripts/install.py /path/to/project
```

### Validate installation

```bash
bash scripts/doctor.sh /path/to/project
```

---

## What gets installed

The installer merges or creates:

- `.claude/skills/...`
- `.claude/hooks/...`
- `.claude/agents/...`
- `.claude/tools/...`
- `docker/commands/...`
- `CLAUDE.md`
- `ARCHITECTURE.md`
- `.docker-data/...`
- `.claude/cache/runtime_state.json`

---

## Manual install

If you do not want to use the installer, copy these groups manually:

### Claude files
- `kit/claude/skills`
- `kit/claude/hooks`
- `kit/claude/agents`
- `kit/claude/tools`

### Docker command wrappers
- `kit/docker/commands`

### Templates
- `kit/templates/CLAUDE.md`
- `kit/templates/ARCHITECTURE.md`

Create these dirs in the target project:

```text
.claude/cache
.docker-data/logs
.docker-data/test-results
.docker-data/command-output
```

---

## After install

Review:

- `CLAUDE.md`
- `ARCHITECTURE.md`

Then confirm:

- hooks are executable
- wrapper scripts are executable
- runtime MCP server name matches your installed config

---

## Next steps

1. bootstrap cache
2. run packaging plan
3. run resolve-packaging
4. test runtime execution through containers

## MCP setup

This toolkit expects two MCP servers:

### 1. docker-hub
Used for image discovery and validation.

Install example:

```bash
cd ~/Documents
git clone https://github.com/docker/hub-mcp.git
cd hub-mcp
npm install
npm run build
claude mcp add --transport stdio docker-hub -- \
  node ~/Documents/hub-mcp/dist/index.js --transport=stdio