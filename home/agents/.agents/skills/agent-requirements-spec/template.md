# <Feature name>

## 1. Context &amp; Target State

**Objective:** *1–2 sentences: the exact end state and why it matters.*

**Decision Heuristic:** *One rule for trade-offs under ambiguity.*

**Codebase Anchors:**

- *Exact file path, directory, or pattern to follow.*

## 2. Functional Requirements

**Core Behavior:**

- **core-<slug>:** *Given <input/state>, the system <state change>, and returns/emits <output>.*

**Edge Cases:**

*List only the important ones. Label each `handled` (exact behavior) or `rejected` (exact error).*

- **edge-<slug>:** *<Exact case> → handled: <exact behavior> | rejected: <exact error>.*

Anything not listed above: fail fast with a clear error.

## 3. Guardrails &amp; Boundaries

- *Forbidden action or scope limit, naming a concrete path, file, or action.*

## 4. Estimated Change

| File | Estimated +/- LOC |
|---|---:|
| `<path>` | `+<added> / -<removed>` |
| **Total** | **`+<total added> / -<total removed>`** |

## 5. Tasks

*Each Task is one independent PR that leaves main green. Every core- and edge- ID appears in exactly one Task. A Task may list several verifies, comma-separated. Pick each verify level (types, unit, component, wiring) with the `verification-strategy` skill. `live:` is a concrete scenario on the real surface and its pass condition, or `n/a: <reason>`.*

**Order:** *Landing order and dependency graph, e.g. `task-a → task-b; task-c independent`.*

Every Task: `npm run typecheck` and `npm test` pass, and each new test fails with its behavior removed.

- [ ] **task-<slug>:** *<what this PR builds>* — implements: core-<slug>, edge-<slug> — touches: `<path>`, `<path>` — verify: `<command>` (<level>) — live: `<command>` → *<pass condition>* — after: task-<slug>
