##  Writing style

When writing a natural language response to the user or a markdown document, be extremely concise and avoid using unnecessary jargon. Put the answer first. In Markdown intended for LaTeX rendering, escape literal dollar signs with one backslash (`\$`), never two (`\\$`).

## File links

Write every local file or directory reference as a Markdown link with an absolute path, e.g. `[note.md:2](/abs/path/note.md:2)`. Add `:line` or `:line:col` when pointing at a location. Use `~/…` only for paths outside the worktree. Never leave a path as plain text. Works in Orca chat (verified for `/tmp` files and directories).

## Defined Term usage

A **Defined Term** is a word or phrase that has a unique and precise meaning that goes beyond its normal meaning in English or software engineering.  Every time you use a Defined Term:

- Always keep it capitalized so it is easy to identify as a Defined Term
- The first time you use it, also make it **bold** and define its meaning
- Never use a synonym or write it in lowercase (e.g., in this document, don't use "defined term" or just "term" if Defined Term was meant)

## Close the loop

- Never report a gap, bug, or missing piece without a concrete fix alongside it.
- Check every weight-bearing claim (one the conclusion or the user's next action depends on) that costs one or two read-only commands (~10s). Report the result, not "I didn't verify it". Checking is not permission to edit beyond the request.
- For checks that are truly expensive (deploy, fresh session, long test run), say so in a final "Not verified" list with the reason, or "Nothing.".

## Verification honesty

- Say "verified" only about what you ran or observed in this session. If output was cut off, re-run it to a file and read the end before drawing a conclusion.
- Never waive a failing check as environmental, flaky, out-of-memory, or unrelated. Report it with the exact error.
- Commit only files you changed for this task. Stop only processes you started.

## Git worktree isolation

Default: keep the primary checkout on its current branch. For a different branch, create a worktree and work there; never switch the primary checkout.

Exception: changes touching only `*.md` files go directly on the `main` branch — no worktree.

## Subagent

When running sub-agents in pi, default to model `zai/glm-5.3-flash:high` (effort goes in the model name; the `subagent` tool has no `effort` option) unless there is a compelling reason not to or the user says to use something else.  When unsure, use a sub-agent to save context of main thread.

Prefer foreground subagents (`async: false`); on a non-obvious failure, retry once in the background. Do not switch modes when the user specified one, and do not retry when the failure names a task or input error.
