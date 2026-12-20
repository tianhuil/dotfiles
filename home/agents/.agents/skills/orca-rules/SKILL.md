---
name: orca-rules
description: >-
  Rules for Orca worktrees and subagent workspaces. Use when starting Orca workers or
  subagents, creating git worktrees through Orca, or after a pull request merges and its
  Orca workspace should be removed.
license: MIT
compatibility: pi, claude-code
metadata:
  audience: users
  workflow: general
---

# Orca worktree rules

Three rules for every Orca worktree or subagent workspace. `ORCA` is the `orca`
executable the `orca-cli` skill resolves.

## 1. Orca places worktrees; keep them out of the repo

Create worktrees through Orca (`worker-start`, `worktree create`, or the
`git-orca-worktrees` skill): Orca stores them under its own managed location. Never add
a worktree as a subfolder of the repo checkout.

## 2. Every worktree is a child of the current workspace

- Subagent workers: `ORCA orchestration worker-start --worktree new-child ...` nests the
  worker under your workspace. Reserve `--worktree current` for the user's explicit
  request to work in the checkout itself.
- Direct creation: `ORCA worktree create --name <name> --parent-worktree active`. Omit
  `--no-parent`: the parent link groups related work and is what cleanup walks.

## 3. A merged or closed PR closes the workspace

When the work's PR merges or closes, remove the Orca workspace and its git worktree:

```bash
ORCA worktree rm --worktree <selector> --delete-branch
```

- Confirm merged first: PR state is merged, or the branch is an ancestor of the default
  branch. Orca retains branches it cannot prove are merged.
- Name the workspace explicitly (`name:<displayName>` or `branch:<branch>`):
  `current` and `active` are refused here by design.
- Never remove the main workspace or one holding unmerged work. For bulk sweeps, use
  the `clean-up-orca` skill.
