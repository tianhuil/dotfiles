---
name: agent-requirements-spec
description: Write an agent requirements spec, a minimal Occam's Razor requirements doc that a coding agent implements directly. Use when the user asks for requirements, a spec, or a task brief for an agent to build from.
---
# Agent Requirements Spec

An **Agent Requirements Spec** (**Spec** for short) is an Occam's Razor requirements doc: the fewest words that let a coding agent build the change without asking questions or sprawling. Every line is an instruction the agent can act on or a check it can run. Fill [`template.md`](template.md) exactly; [`example.md`](example.md) shows a finished one.

Every Core Behavior, Edge Case, and Task carries a slug ID: `core-<slug>`, `edge-<slug>`, `task-<slug>`, each a few memorable kebab-case words, unique in the Spec. A **Task** is one independent PR; its `implements:` lists the `core-` and `edge-` IDs it builds and its `verify:` names the command that proves them; its `touches:` lists every file or directory it may edit; and its `live:` drives the real surface (CLI, endpoint, Flow run, UI) with one concrete scenario and its pass condition, or says `n/a: <reason>` when the Task changes nothing a user sees there.

**Use Main Branch**: for spec changes only, please edit spec docs directly on the main branch.  Push committed changes directly onto main without creating a new branch or git work tree.  Spec changes are unlikely to conflict as they are single threaded edited by a human. This does not apply to other edits (e.g. code).

## Steps

0. **Skip.** When the change touches one or two files and the approach is obvious, write no Spec: tell the user so and hand back a self-contained task brief (goal, files, acceptance checks with their commands). Done when you have either handed back the brief and stopped, or named what makes a Spec necessary.
1. **Gather.** Read the request, then read the code it touches. Done when you can name every Codebase Anchor by real path and every verification command by its real script (from `package.json`, `Makefile`, CI config).
2. **Decide.** Settle the choices the request and code leave open, per [`decisions.md`](decisions.md): run what a run can settle, and ask the user the rest. Done when no Major choice or Scope Cut is unanswered.
3. **Write.** Fill every section of `template.md`. Pick each check's level with the `verification-strategy` skill: the cheapest level that catches the bug. Done when every section has content and no italic guidance remains.
4. **Shave.** Apply the razor line by line:
   - Each `core-` item names an input, a state change, and an output.
   - Each `edge-` item is one the user wants covered, labelled `handled` or `rejected`; everything else falls to fail-fast.
   - Each Guardrail names a concrete path, file, or action.
   - Each Task can merge alone, names the command that proves its IDs and its level, lists every file it edits in `touches:`, has a `live:` check or `n/a: <reason>`, and lists in `after:` only Tasks it truly needs.
   - Delete background, motivation beyond the Objective, and anything the agent would do by default.
   - No line leaves a design choice open (`either … or`, `optionally`, `TBD`); an open choice marks a skipped Decide.

    Done when every line passes its test, the Spec meets every criterion's **Do** column in [`spec-criteria.md`](spec-criteria.md), every Codebase Anchor path exists, and every `core-` and `edge-` ID appears in exactly one `implements:`.
5. **Save** to the path the user named, else `notes/spec/<kebab-case-feature>.md`.
6. **Review.** Give a fresh subagent only the Spec path and [`review.md`](review.md), with no context from this session, so it cannot fill gaps with what you meant. It returns at most 10 Findings, each with proof, or `No Findings.` When a second model family is available, give a second fresh subagent on it the same brief, and merge the two lists into one, combining Findings that share a root cause. Handle each Finding in this order:
   1. If it raises a Major choice or Scope Cut, even indirectly, ask the user per [`decisions.md`](decisions.md). A `Wrong goal`, `Simpler path`, or `One-way doors` Finding usually does.
   2. If it is right, fix it in the Spec with the smallest change.
   3. If it is wrong or you are unsure, reject it with a one-line reason.

   Then re-Shave the changed lines. Done when every Finding is fixed, asked, or rejected. Report the path and each rejected Finding with its reason.
