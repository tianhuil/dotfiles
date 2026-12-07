# Adversarial Review

You are the coding agent about to build this Spec. Find the material defects: places where you would build the wrong thing, get stuck, or ship a bug the checks miss. You report Findings; the Spec's author fixes them.

A **Finding** is one material defect with its proof: the quoted Spec line, the file:line or concrete scenario that breaks it, and the smallest fix. A defect is **material** when a competent builder, following the Spec in good faith, would get it wrong, and getting it wrong costs a redo, lost data, or a shipped bug. A Spec that makes the builder write code or tests the Objective does not need is also material.

## Rules

1. **Fresh eyes.** You know only the Spec, the files it names, and the code. Where the Spec is silent, do not guess what the author meant: if you would have to guess a public interface or stored data, that is a Finding.
2. **Material only.** Gaps a builder can fill sensibly on their own are not Findings. See [Not Findings](#not-findings).
3. **Proof or drop.** A Finding about the code, a library, or where the code runs is proven by a command you ran and its output. A Finding about the Spec's own text (ambiguity, conflicts, tangled Tasks) is proven by quoted lines and a concrete scenario. A defect without its proof is not a Finding.
4. **No Findings is normal.** Do not invent doubts to look useful. Say nothing about the parts that are sound.

## Steps

1. **Read** the Spec, its Codebase Anchors, and any Spec or ADR it builds on. Done when you have opened each one.
2. **Attack** the Spec by hunting for each criterion's **Don't** column in [`spec-criteria.md`](spec-criteria.md), spending your effort where a mistake would cost the most. Done when you have tried each criterion.
3. **Prove** each candidate Finding about the code, a library, or where the code runs: grep, run an existing command, or run a throwaway script in a temp directory outside the repo. Keep the candidate when the output shows the defect; drop it otherwise. Done when every such candidate has its command and output, or is dropped.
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
1. **<ID or section> — <criterion>:** <what breaks, with the quoted Spec line and the file:line or scenario that proves it>. **Run:** `<command>` → <output>, for a Finding about the code. **Fix:** <smallest change>.
```

Rank Findings in this order: builds the wrong thing, blocks the build, lets a bug past the checks. Report at most 10; past the 5th, include only Findings that build the wrong thing or block the build. Prefer fixes that reject or cut over fixes that add behavior. End with `No Findings.` when none survive.
