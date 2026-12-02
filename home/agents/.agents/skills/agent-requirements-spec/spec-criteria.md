# Spec Criteria

The writer builds the Spec to each criterion's **Do**. The reviewer hunts for each criterion's **Don't**; a Spec that does one is a Finding.

| Criterion | Do | Don't |
|---|---|---|
| **Wrong goal** | Write an Objective that solves the problem the Spec describes, and `core-` items that, built as written, reach it. | Specify what the code already does, or `core-` items that stop short of the Objective. |
| **Simpler path** | Use existing code, a library, or a Scope Cut (per [`decisions.md`](decisions.md)) when it meets the Objective with much less code, and name it. | Specify new code where existing code would do. |
| **Load-bearing assumption** | Check every claim the design depends on, stated or not, about the code, a library, or where the code runs (working directory, installed dependencies, which process owns which state) against the source line that proves it. | Rest the design on a claim that is false or unchecked. |
| **One-way doors** | Settle every Major choice (per [`decisions.md`](decisions.md)), and give every irreversible change a migration or rollback for existing data, config, and users. | Leave a Major choice open, or make an irreversible change with no way back. |
| **Ambiguity** | Define every function, type, or file the Spec relies on that the code lacks, so two competent agents build the same public interfaces and stored data. | Leave room for two competent agents to build different public interfaces or stored data, such as by naming a function, type, or file that neither exists in the code nor is defined in the Spec. |
| **Conflicts** | Say so when the Spec changes another Spec, ADR, Guardrail, or existing behavior. | Contradict one silently. |
| **Uncovered failures** | Add an `edge-` item for each likely input or failure (bad input, partial write, retry, duplicate or concurrent run) that would lose data, corrupt state, or leave the user stuck with no message saying what to do next. Everything else falls to fail-fast. | Leave such a failure to fail-fast. |
| **Over-handling** | 80/20 the edge cases, preferring simple over exhaustive. Keep cheap guards against silent harm; cut the rest to fail-fast and name them in one "Not handled, on purpose" line so the builder does not add them back. | Spend real code or test setup (a special fixture, a huge file, exact-output tests) on a case that cannot happen as designed, that fail-fast already handles safely, that follows from a `core-` item, or that another check already covers. |
| **Security** | Add a Guardrail when the change crosses an auth boundary or handles secrets or user data. | Cross one with no Guardrail. |
| **Checks that can't fail** | Give each `done-` item a setup that reaches the state it claims to test, a check that exercises every ID in its `covers:`, and, where a behavior's silent failure would matter, a test that fails with that behavior removed. | Test a state the setup cannot reach (such as a single in-memory instance testing behavior across restarts), claim an ID in `covers:` the check does not exercise, or write a test that still passes with the behavior removed when that behavior's silent failure would matter. |
