#!/usr/bin/env bash
set -euo pipefail

# Install or refresh pstack across every detected agent harness (Claude Code, pi, agy).
# Called from setup.sh after stow and setup_claude.sh so ~/.pi/agent/settings.json
# and ~/.claude/settings.json are already in place.
#
#   claude: add marketplace + install plugin in user scope (both commands are idempotent)
#   pi:     update the git package declared in ~/.pi/agent/settings.json (clones if absent,
#           fetches latest if present, never rewrites the stowed settings.json symlink)
#   agy:    stage pstack-agy via open-pstack and run `agy plugin install` (idempotent)

REPO="michael-denyer/pstack-claude"
rc=0

if command -v claude >/dev/null 2>&1; then
  if ! (claude plugin marketplace add --scope user "$REPO" && claude plugin install --scope user pstack@pstack-claude); then
    echo "WARNING: failed to install pstack for Claude Code" >&2
    rc=1
  fi
fi

if command -v pi >/dev/null 2>&1; then
  if ! pi update --no-approve --extension "git:github.com/$REPO"; then
    echo "WARNING: failed to install pstack for pi" >&2
    rc=1
  fi
fi

if command -v agy >/dev/null 2>&1; then
  if command -v npx >/dev/null 2>&1; then
    if ! npx --yes open-pstack --only agy --yes; then
      echo "WARNING: failed to install pstack for agy" >&2
      rc=1
    fi
  else
    echo "WARNING: npx not found; skipping pstack install for agy" >&2
  fi
fi

exit "$rc"
