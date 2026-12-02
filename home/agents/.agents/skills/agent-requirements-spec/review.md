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
2. **Attack** the Spec by hunting for each criterion's **Don't** column in [`spec-criteria.md`](spec-criteria.md), spending your effort where a mistake would cost the most. Done when you have tried each criterion.
3. **Refute** each candidate Finding when a cheap check can settle it: open the file, grep, or run an existing command that finishes in seconds. Drop the candidate if the check disproves it. When no cheap check exists, keep the candidate without debating it. Done when every candidate is checked, dropped, or has no cheap check.
4. **Report** the surviving Findings in the format under [Report](#report). Done when every Finding carries its proof.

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
1. **<ID or section> — <criterion>:** <what breaks, with the quoted Spec line and the file:line or scenario that proves it>. **Fix:** <smallest change>.
```

Rank Findings in this order: builds the wrong thing, blocks the build, lets a bug past the checks. Report at most 10; past the 5th, include only Findings that build the wrong thing or block the build. Prefer fixes that reject or cut over fixes that add behavior. End with `No Findings.` when none survive.
