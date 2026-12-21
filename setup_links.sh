#!/usr/bin/env bash
set -euo pipefail

# Expose the shared ~/.agents tree to every agent harness via per-entry symlinks.
# setup.sh runs this AFTER stow, so ~/.agents/{skills,commands} already exist.
#
#   ~/.agents/skills/<name>/   — pi reads natively; Claude Code does not
#   ~/.agents/commands/*.md    — no tool reads this; linked into each tool's command dir
#   ~/.agents/AGENTS.md        — global instructions (source); linked to pi, Claude (CLAUDE.md), agy (GEMINI.md)
#
# Shared commands (home/agents/.agents/commands) must stay portable: only `description`/
# `argument-hint` frontmatter and $ARGUMENTS ($1 is 0-based in Claude, 1-based in pi;
# pi expands neither !`cmd` nor @file).
#
# Entries the tool already owns (real files/dirs, e.g. Claude's synced/ or
# plannotator-*) are never overwritten. Links whose source disappeared are pruned.

SRC="$HOME/.agents"

# link_each <src-dir> <dst-dir> <filter>: symlink each matching entry of src into dst.
link_each() {
  local src=$1 dst=$2 filter=$3 p d
  [ -d "$src" ] || return 0
  mkdir -p "$dst"
  for p in "$src"/*; do
    "$filter" "$p" || continue
    d="$dst/$(basename "$p")"
    if [ -e "$d" ] && [ ! -L "$d" ]; then
      echo "WARNING: $d exists and is not a symlink; skipping" >&2
      continue
    fi
    ln -sfn "$p" "$d"
  done
  # Prune dangling links that point into src (leave links other tools own alone).
  for d in "$dst"/*; do
    [ -L "$d" ] && [ ! -e "$d" ] && [[ "$(readlink "$d")" == "$src"/* ]] && rm -f "$d"
  done
  return 0
}

is_skill() { [ -f "$1/SKILL.md" ]; }
is_md()    { [ -f "$1" ] && [[ "$1" == *.md ]]; }

# Per-entry links, not one ~/.claude/skills → ~/.agents/skills symlink: Claude Code
# writes its claude.ai account-skill sync to ~/.claude/skills/synced/ and the location
# is not configurable (anthropics/claude-code#101422, closed not-planned). A folder
# link would leak synced/ and .trash/ into the shared tree, where pi discovers the
# synced skills too. Keep ~/.claude/skills a real dir so synced/ stays Claude-local.
link_each "$SRC/skills"   "$HOME/.claude/skills"            is_skill
link_each "$SRC/commands" "$HOME/.claude/commands"          is_md
link_each "$SRC/commands" "$HOME/.pi/agent/prompts"         is_md

# Global instructions: ~/.agents/AGENTS.md is the source; each harness reads its own name.
link_instructions() {
  local d=$1
  if [ -e "$d" ] && [ ! -L "$d" ]; then
    echo "WARNING: $d exists and is not a symlink; skipping" >&2
    return 0
  fi
  mkdir -p "$(dirname "$d")"
  ln -sfn "$SRC/AGENTS.md" "$d"
}
link_instructions "$HOME/.pi/agent/AGENTS.md"
link_instructions "$HOME/.claude/CLAUDE.md"
link_instructions "$HOME/.gemini/GEMINI.md"

echo "Linked ~/.agents skills/commands → Claude, pi, agy"
