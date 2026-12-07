# Decisions

Settle every choice the request and code leave open before writing the Spec.

A choice is **Major** if a wrong guess would mean redoing the build:

- it changes a public interface (API, CLI, file format), a stored data shape, a dependency, or an auth boundary;
- it is irreversible (migration, deletion); or
- it changes the Objective.

A **Scope Cut** is a small pull back in a requested feature that greatly simplifies the code, such as dropping a rarely used option or narrowing supported inputs.

## Steps

1. **List** every open choice and every Scope Cut.
2. **Run** each choice a run can settle (how the code or a library behaves, whether an approach works, how fast it is): probe the current tree, or build a throwaway prototype outside the repo with the `prototype` skill, and decide from the output. Done when each such choice has the command and output that settled it.
3. **Ask** the user every remaining Major choice and Scope Cut (product or preference calls no run can settle) in one batch, at most 5 in total, in the format under [Template](#template) so they can reply `1a 2b`. In the same batch, ask for the Objective, Decision Heuristic, or important edge cases if the request doesn't give them.
4. **Decide** every other choice yourself with the Decision Heuristic, without asking.
5. **Record** each answer in the Spec as a `core-`, `edge-`, or Guardrail line; a choice settled by a run cites its command and result on that line. Write an accepted Scope Cut as the narrower behavior, plus a Guardrail forbidding the part cut.

## Template

Number the questions; letter the options; put your recommendation first.

```markdown
**1. <Choice, as a question>?**
- **a) <Option> (recommended):** <one-line trade-off>
- **b) <Option>:** <one-line trade-off>
- **c) <Option>:** <one-line trade-off>

**2. <Choice, as a question>?**
- **a) <Option> (recommended):** <one-line trade-off>
- **b) <Option>:** <one-line trade-off>

**3. Scope Cut: <drop or narrow X>?**
- **a) Cut (recommended):** <what gets simpler>
- **b) Keep:** <what the user keeps>

Reply like `1a 2b`, or `ok` to take every recommendation.
```
