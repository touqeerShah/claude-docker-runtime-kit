# Roadmap

## Vision

Make Claude Code usable as a container-first engineering assistant for real projects.

That means:

- deterministic packaging understanding
- request-aware activation
- container-only runtime execution
- observable runtime behavior
- low-friction install into new repos
- safe scratch execution for one-off experiments

---

## v0.1.0 — Public starter release

Goal: publish a reusable public repo people can try on their own machines.

### Scope
- packaging detector
- draft planner
- resolver
- image report flow
- runtime MCP with:
  - `resolve_images`
  - `compose_up`
  - `compose_down`
  - `compose_ps`
  - `compose_logs`
  - `exec_app`
  - `exec_task_runner`
  - `rebuild`
  - `read_container_output`
  - `copy_from_container`
- hooks
- wrapper scripts
- `CLAUDE.md`
- `ARCHITECTURE.md`
- bootstrap scripts
- doctor script
- at least one Node example
- at least one Python example

### Exit criteria
- public repo structure is clean
- install flow works
- example projects can be dockerized and run
- basic end-to-end flow is documented

---

## v0.2.0 — Scratch execution release

Goal: support non-project package tests and one-off experiments cleanly.

### Scope
- `exec_scratch`
- resolver support for scratch routing
- planner support for scratch capability
- docs for project vs scratch execution
- examples:
  - Python package demo
  - Node package demo

### Exit criteria
- unrelated package demos do not run inside project containers
- scratch execution is documented and tested

---

## v0.3.0 — Validation and enforcement release

Goal: make actual behavior match the policy more strongly.

### Scope
- stronger post-change validation
- better hook enforcement
- runtime-state integration improvements
- better completion checks
- more reliable container-exec delegation

### Exit criteria
- meaningful app-code changes trigger validation when feasible
- host runtime drift is harder to trigger accidentally

---

## v0.4.0 — Better distribution

Goal: reduce install friction.

### Scope
- improved installer
- doctor improvements
- optional CLI packaging
- template repositories
- release assets

### Exit criteria
- new users can try it quickly with minimal manual setup

---

## v0.5.0 — Broader ecosystem support

Goal: support more stacks and more polished workflows.

### Scope
- more framework detection
- more example projects
- stronger tests
- more runtime MCP tools
- better docs and troubleshooting

### Candidate targets
- Django
- FastAPI
- Express
- NestJS
- Vite
- monorepo variants

---

## Known open questions

- how much validation should be automatic after edits
- how aggressive hooks should be
- how scratch containers should persist outputs
- when to use wrappers vs MCP direct execution
- how much project state should live in cache vs runtime MCP

---

## Near-term next steps

1. clean public repo layout
2. add README and starter docs
3. finalize detector/planner/resolver files on disk
4. implement `exec_scratch`
5. add example projects
6. run end-to-end tests
