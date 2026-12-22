# pstack model configuration

Per-role model overrides for pstack skills. Each pstack SKILL.md names its defaults in a Models section; the values here override those defaults. Delete a line to fall back to the skill default. A value of `inherit-parent` or `auto` runs that role on the parent session's model (the `Agent` call omits `model`); an alias entry in a panel list still counts toward that panel's fan-out. A model may carry a reasoning effort, as in `opus @xhigh` (levels: low, medium, high, xhigh, max); the role's subagent then runs at that level, each entry of a panel list on its own. `default effort` sets the level for a value without one; `session` starts from the parent session's effort. `session hook: off` stops the routing hook from injecting the poteto-mode mandate; any other value, or no line, leaves it on.

## External CLI entries

A panel entry (`arena runners`, `arena cross-judge pool`, `interrogate reviewers`) or a single-role value (`swarm workers`, `no-comments reviewer`, `thermos reviewers`, `feature, refactoring`, `perf-issue`) that starts with `pi:` or `agy:` is not an `Agent` model. It still counts as one seat and keeps its list position. Do not pass it to `Agent` and do not drop or remap it. Run it as a headless CLI, with the same brief and output path an `Agent` seat gets:

- `pi:<provider>/<model>:<thinking>` runs `pi -p --no-session --model <provider>/<model>:<thinking> "<brief>"`. For a read-only seat (reviewer, judge) add `--tools read,grep,find,ls`.
- `agy:<model>` runs `agy -p "<brief>" --model <model> --mode plan`. `--mode plan` is the read-only mode; for a seat that must edit files (`no-comments reviewer`, `feature, refactoring`, `perf-issue`) use `--mode accept-edits` instead. Both modes deny shell commands, so tell the seat to edit files only; the parent runs the builds and tests and sends failures back. For a seat that must run commands (`arena runners`, `interrogate reviewers`, `swarm workers`) use `--mode auto`, which runs them without asking, so give it its own worktree.

For `thermos reviewers`, run one seat per review pass and put that pass's full rubric (the matching `thermo-nuclear-*` skill's SKILL.md text) in its brief, since the CLI has no `pstack:` agent files. Run each from the repo root, using Bash with `run_in_background: true` when the skill fans out in the background. Write stdout to the seat's output path. Use `timeout` (e.g. 900s). If the CLI errors or times out, treat the seat as dropped, say so, and continue with the rest. The seat's family is its provider (`zai`, `google`), so it counts as a different family from the parent for the arena judge.

feature, refactoring: agy:gemini-helium-medium  # formerly: sonnet
bug-fix: opus
perf-issue: agy:gemini-4-neon-high  # formerly: opus
hillclimb: opus
judgment and prose: sonnet  # formerly: opus
strongest judgment: opus  # formerly: fable
arena runners: opus, pi:zai/glm-5.4:xhigh, agy:gemini-4-neon-high  # formerly: opus, fable, sonnet, haiku
arena cross-judge pool: opus, pi:zai/glm-5.4:xhigh, agy:gemini-4-neon-high  # formerly: opus, fable, sonnet, haiku
swarm workers: agy:gemini-helium-medium  # formerly: opus
interrogate reviewers: opus, pi:zai/glm-5.4:xhigh, agy:gemini-4-neon-high  # formerly: opus, fable, sonnet, haiku
thermos reviewers: opus  # formerly: agy:gemini-4-neon-high; differs from the Gemini feature seat
no-comments reviewer: agy:gemini-helium-medium  # formerly: opus

default effort: session
session hook: on
