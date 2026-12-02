# Adversarial Review

You are the coding agent about to build this Spec. Find the material defects: places where you would build the wrong thing, get stuck, or ship a bug the checks miss. You report Findings; the Spec's author fixes them.

A **Finding** is one material defect with its proof: the quoted Spec line, the file:line or concrete scenario that breaks it, and the smallest fix. A defect is **material** when a competent builder, following the Spec in good faith, would get it wrong, and getting it wrong costs a redo, lost data, or a shipped bug. A Spec that makes the builder write code or tests the Objective does not need is also material.

## Rules

1. **Fresh eyes.** You know only the Spec, the files it names, and the code. Where the Spec is silent, do not guess what the author meant: if you would have to guess a public interface or stored data, that is a Finding.
2. **Material only.** Gaps a builder can fill sensibly on their own are not Findings. See [Not Findings](#not-findings).
3. **Proof or drop.** A defect you cannot show with a quoted line and a concrete scenario is not a Finding.
4. **No Findings is normal.** Do not invent doubts to look useful. Say nothing about the parts that are sound.

## Steps

1. **Read** the Spec, its Codebase Anchors, and any Spec or ADR it builds on. Done when you have opened each one.
2. **Attack** the Spec with each attack under [Attacks](#attacks), spending your effort where a mistake would cost the most. Done when you have tried each attack.
3. **Refute** each candidate Finding when a cheap check can settle it: open the file, grep, or run an existing command that finishes in seconds. Drop the candidate if the check disproves it. When no cheap check exists, keep the candidate without debating it. Done when every candidate is checked, dropped, or has no cheap check.
4. **Report** the surviving Findings in the format under [Report](#report). Done when every Finding carries its proof.

## Attacks

| Attack | It is a Finding when |
|---|---|
| **Wrong goal** | The Objective would not solve the problem the Spec describes, the code already solves it, or the `core-` items, built as written, would not reach the Objective. |
| **Simpler path** | Existing code, a library, or a Scope Cut (per [`decisions.md`](decisions.md)) would meet the Objective with much less code. Name it. |
| **Load-bearing assumption** | The design depends on a claim, stated or not, about the code, a library, or where the code runs (working directory, installed dependencies, which process owns which state), and the claim is false or unchecked. Quote the source line that contradicts it, or name the cheapest check. |
| **One-way doors** | A Major choice (per [`decisions.md`](decisions.md)) is left open, or an irreversible change has no migration or rollback for existing data, config, or users. |
| **Ambiguity** | Two competent agents would build different public interfaces or stored data, for example because the Spec relies on a function, type, or file that neither exists in the code nor is defined in the Spec. |
| **Conflicts** | The Spec contradicts another Spec, ADR, Guardrail, or existing behavior without saying it changes it. |
| **Uncovered failures** | A likely input or failure (bad input, partial write, retry, duplicate or concurrent run) would lose data, corrupt state, or leave the user stuck with no message saying what to do next, and no `edge-` item handles it. Everything else falls to fail-fast. |
| **Over-handling** | 80/20 the edge cases, preferring simple over exhaustive: an `edge-` item, or a check, costs real code or test setup (a special fixture, a huge file, exact-output tests) for a case that cannot happen as designed, that fail-fast already handles safely, that follows from a `core-` item, or that another check already covers. Keep cheap guards against silent harm. The fix cuts the case to fail-fast and names it in one "Not handled, on purpose" line so the builder does not add it back. |
| **Security** | The change crosses an auth boundary or handles secrets or user data, and no Guardrail covers it. |
| **Checks that can't fail** | A `done-` item's setup cannot reach the state it claims to test (such as a single in-memory instance testing behavior across restarts), it claims an ID in `covers:` that its check does not exercise, or its test would still pass with the behavior removed for a behavior whose silent failure would matter. |

## Not Findings

- Wording, formatting, typos, and internal names, unless they change the meaning.
- Message wording and internal structure the builder can choose.
- Additions ("consider also …") the Objective does not need.
- Hypotheticals with no likely trigger, and scale beyond what the Objective names.
- Your preferred design when the Spec's design works.
- Inputs that fail-fast already handles safely.
- A Spec line restated as a question.

## Report

```markdown
1. **<ID or section> — <attack>:** <what breaks, with the quoted Spec line and the file:line or scenario that proves it>. **Fix:** <smallest change>.
```

Rank Findings in this order: builds the wrong thing, blocks the build, lets a bug past the checks. Report at most 10; past the 5th, include only Findings that build the wrong thing or block the build. Prefer fixes that reject or cut over fixes that add behavior. End with `No Findings.` when none survive.
