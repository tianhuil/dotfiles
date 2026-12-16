---
name: dotfiles-agent-skills
description: Adding, removing, or changing agent skills and shared slash commands in the dotfiles Mirror. Use when editing home/agents/.agents/ (skills, commands), setup_skills.sh (REMOTE_SKILLS), setup_links.sh, or the ~/.agents/.skill-lock.json refresh model. Covers the two skill classes (CLI-installed remote vs repo-versioned) and how skills reach pi and Claude Code. For general skill ownership, installation, and audits, first use skill-management.
---

# Dotfiles agent skills

Use `home/agents/.agents/skills/skill-management/SKILL.md` for the general workflow. This skill records the dotfiles-specific layout.

## Layout

- `home/agents/.agents/skills/` is the source of truth for repo-owned skills; GNU Stow exposes it at `~/.agents/skills/`. Do not edit live files under `~/.agents/skills/`.
- `home/agents/.agents/commands/` holds shared slash commands. Keep them portable: `description`/`argument-hint` frontmatter and `$ARGUMENTS` only (`$1` is 0-based in Claude, 1-based in pi; pi expands neither `` !`cmd` `` nor `@file`).
- pi reads `~/.agents/skills/` natively. Claude Code does not, so `setup_links.sh` (run by `setup.sh` after stow) symlinks each skill into `~/.claude/skills/`, each command into `~/.claude/commands/` and `~/.pi/agent/prompts/`.
- `~/.claude/CLAUDE.md` links to `~/.pi/agent/AGENTS.md` (the shared global instructions).
- This repo's project skills (`dotfiles/.agents/skills/`) reach Claude through the symlink `.claude/skills -> ../.agents/skills`.
- Repo-owned skills are stowed directly by name, not under `.agents/skills/local/`.

## Two classes

| Class | Mechanism | Declared in |
|-------|-----------|-------------|
| Remote (wildcard `"<repo>:*"` or named `"<repo>:<skill>"`) | `skills` CLI installs into `~/.agents/skills/`; `~/.agents/.skill-lock.json` maps each name to source repo + hash; every `setup.sh` run refreshes via `npx skills update` | `REMOTE_SKILLS` in `setup_skills.sh` |
| Repo-versioned | real dirs under `home/agents/.agents/skills/<name>`, stowed to `~/.agents/skills/<name>` | the directory itself |

`plannotator-*` are CLI-managed by the plannotator CLI and left alone.

`setup_skills.sh` runs **before** stow. For repo-versioned names it clears stale CLI lock entries and installed copies so `skills update` cannot clobber the stowed versions. It derives the names from the directory (any dir with a `SKILL.md`), so there is no second registry. Keep external skills in `REMOTE_SKILLS`; do not vendor them.

## Add a skill

- **Remote:** append `"<owner>/<repo>:<skill>"` to `REMOTE_SKILLS`, re-run `./setup.sh`. The CLI installs under the `cline` agent alias (global dir `~/.agents/skills/`).
- **Repo-versioned:** add `home/agents/.agents/skills/<name>/SKILL.md`, re-run `./setup.sh` so Stow exposes it and `setup_links.sh` links it for Claude.

A wildcard remote repo can drop new skills into `~/.agents` that collide with a repo-owned name; the cleanup loop removes those.

If the repository moves to project-local `skills-lock.json` installs, drop `setup_skills.sh` and follow `skill-management` instead.
