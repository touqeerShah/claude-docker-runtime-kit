# Concepts

This project has two connected layers.

## Packaging foundation

The packaging foundation is responsible for understanding the repository and deciding what Docker structure is possible.

It includes:

- deterministic detector
- draft planner
- stale-plan guard
- request lifecycle
- resolver-owned activation
- image report generation

The key idea is that support and activation are different things.

### Support

Support answers:
- what the repo can support
- what the repo likely needs
- what files or modes are possible

This lives in draft sections such as:
- `capabilities`
- `defaults`
- `suggested_artifacts`
- `suggested_modes`
- `suggested_roles`

### Activation

Activation answers:
- what this specific request should actually enable

This lives only in:
- `resolved_plan`

---

## Runtime execution layer

The runtime layer runs after packaging exists.

It is responsible for:

- project container execution
- logs and output inspection
- wrapper scripts
- runtime MCP calls
- runtime-state-aware reruns
- post-change validation when feasible

---

## Execution contexts

### App container

Use for normal project execution:
- install
- build
- start
- app checks
- lightweight validation

### Task-runner container

Use for isolated or risky project execution:
- tests
- migrations
- scraping
- integrations
- jobs
- browser automation

### Scratch container

Use for non-project experiments:
- package demos
- one-off proofs of concept
- trying a library outside the repo

---

## Runtime state

Runtime state tracks whether a rerun needs:

- no action
- restart
- rebuild

This lives in:
- `.claude/cache/runtime_state.json`

---

## Observability

Execution should be observable.

Primary paths:

- `.docker-data/logs`
- `.docker-data/test-results`
- `.docker-data/command-output`

And/or runtime MCP log/output tools.

---

## Governing principle

Deterministic code should describe possibility.
The resolver should decide activation.
The runtime layer should execute only through explicit container paths.
