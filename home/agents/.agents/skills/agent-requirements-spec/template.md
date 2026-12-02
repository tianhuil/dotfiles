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

## 4. Definition of Done

*Pick each check's level (types, unit, component, wiring) with the `verification-strategy` skill. Every core- and edge- ID appears in at least one `covers:`.*

- [ ] **done-<slug>:** *<binary check> — verify: cmd: `<command>` (<level>) — covers: core-<slug>, edge-<slug>*
- [ ] **done-tests-can-fail:** *New tests fail when the behavior they cover is removed — verify: cmd: `<test command>` run once with each covered behavior removed — covers: core-<slug>, edge-<slug>*
- [ ] **done-typecheck:** *`npm run typecheck` exits 0 — verify: cmd: `npm run typecheck`*
