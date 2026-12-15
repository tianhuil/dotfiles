#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

command -v stow >/dev/null || { echo "Install stow first: brew install stow"; exit 1; }

# Prepare ~/.agents/skills BEFORE stow: install remote skills via the `skills` CLI
# and clear CLI ownership of repo-stowed skills, so the `agents` stow package can
# own them without clashing with CLI-installed copies (docx/pdf/pptx/... from anthropics).
"$SCRIPT_DIR/setup_skills.sh"

# Stow every package present in this checkout — .stowrc sets --target=$HOME
# and --no-folding. We filter to existing dirs because some packages are
# local-only: e.g. `env` holds a gitignored secret (.env.local) and is absent
# in a fresh clone on any platform — stowing it would abort otherwise.
cd "$SCRIPT_DIR/home"
ALL_PKGS=(shell git ssh node bun tmux stubby bin scripts cursor zellij worktrunk opencode env omp pi agents)
PKGS=()
for pkg in "${ALL_PKGS[@]}"; do
  [ -d "$pkg" ] && PKGS+=("$pkg")
done

# Host Clones can move between machines. Remove stale symlinks created by an
# older clone path so Stow can recreate them from this clone.
python3 - "$SCRIPT_DIR/home" "$HOME" "${PKGS[@]}" <<'PY'
import os
import sys

home_dir, target_dir, *packages = sys.argv[1:]
for package in packages:
    package_dir = os.path.join(home_dir, package)
    for root, _dirs, files in os.walk(package_dir):
        for name in files:
            source = os.path.join(root, name)
            relative = os.path.relpath(source, package_dir)
            target = os.path.join(target_dir, relative)
            if not os.path.islink(target):
                continue
            if os.path.realpath(target) == os.path.realpath(source):
                continue
            if "/dotfiles/" in os.path.realpath(target):
                os.unlink(target)
                print(f"Removed stale link {target}")
PY

# Stow 2.4 never removes a link whose file has since left a package (there is
# no stale-link handling), so every removed file or package leaves a dangling
# symlink under $HOME. One such orphan, ~/.claude/settings.json.bak from the
# retired `claude` package, made Orca refuse its hook backup on every start for
# 11 weeks (2026-09-30 → 12-15); 50+ ~/.config/opencode/skills/* links outlived
# the move to the central `agents` package. Sweep $HOME (less heavy non-Stow
# subtrees) for dangling links into any dotfiles clone. A dangling link carries
# no content, and the `stow --restow` below recreates any link whose file still
# exists here. Must walk all of $HOME, not just current packages' directories:
# a retired package's directory is no longer in that list. ~1s on macOS, ~4s on
# the server. find's own exit status is ignored: unreadable directories (e.g.
# TCC-protected paths on macOS) make it exit 1 after reporting every link.
(
  find "$HOME" -maxdepth 5 -mindepth 1 \
  \( -name node_modules -o -name .git -o -name Library -o -name .Trash -o -name .cache -o -name Music \
     -o -name versions -o -name extensions -o -name "Code - Insiders" -o -name orca -o -name Code \
     -o -name pnpm -o -name mise -o -name uv -o -name fnm -o -name volta -o -name .rustup \
     -o -name registry -o -name sessions -o -name file-history -o -name Cache -o -name .npm -o -name .bun \
     -o -name go -o -name .npm-packages -o -name .vscode -o -name .cursor-server -o -name .antigravity \
     -o -name .codeium -o -name .windsurf -o -name .docker -o -name .gradle -o -name .m2 -o -name .pyenv \
     -o -name .asdf -o -name .vite-plus -o -name .parcel -o -name .turbo -o -name .next \) -prune \
  -o -type l ! -exec test -e {} \; -print 2>/dev/null || true
) | while IFS= read -r link; do
  case "$(readlink "$link")" in
    *dotfiles/*) rm "$link" && echo "Removed stale stow link $link" ;;
  esac
done

stow --restow "${PKGS[@]}"

# Link the shared ~/.agents skills/commands into each harness's own dirs
# (Claude Code doesn't read ~/.agents; nothing reads ~/.agents/commands natively).
"$SCRIPT_DIR/setup_links.sh"

# npm writes auth tokens to its user config on `npm login`; keep them out of the
# stowed (tracked) .npmrc. NPM_CONFIG_USERCONFIG in .coreenv redirects npm's user
# config to the gitignored ~/.npmrc.secrets; this strip is defense-in-depth for
# shells that didn't source .coreenv.
NODE_NPMRC="$SCRIPT_DIR/home/node/.npmrc"
if grep -qs '_authToken' "$NODE_NPMRC"; then
  awk '!/_authToken/' "$NODE_NPMRC" > "$NODE_NPMRC.tmp"
  mv "$NODE_NPMRC.tmp" "$NODE_NPMRC"
  echo "WARNING: stripped leaked _authToken from home/node/.npmrc (use ~/.npmrc.secrets)" >&2
fi
touch "$HOME/.npmrc.secrets"

# Steps stow can't express
# git expands ~ itself, so keep the value neutral across machines
# (an absolute path here would leak this box's HOME into the repo file)
git config --global core.excludesfile '~/.gitignore_global'

# Claude Code default permission mode (see setup_claude.sh for why it's not stowed)
"$SCRIPT_DIR/setup_claude.sh"

# Init submodules
cd "$SCRIPT_DIR"
git submodule update --init --recursive

# Build local open-queue plugin
if [ -d ~/.config/opencode/plugins/open-queue ] && command -v bun >/dev/null 2>&1; then
  (cd ~/.config/opencode/plugins/open-queue && bun install && bun run build)
fi

# Install pi extension dependencies.
if [ -d ~/.pi/agent/extensions/models-filter ] && command -v bun >/dev/null 2>&1; then
  (cd ~/.pi/agent/extensions/models-filter && bun install)
fi

# RTK opencode integration
command -v rtk >/dev/null 2>&1 && rtk init -g --opencode

# Generate cached shell init/completion files (avoids subprocess on every shell start)
# Usage: cache_output <command> <args...> <output-file>
cache_output() {
  local file="${@: -1}"
  local cmd="${@:1:$#-1}"
  if command -v "${cmd%% *}" &>/dev/null && [ ! -f "$file" ]; then
    mkdir -p "$(dirname "$file")"
    $cmd > "$file"
    echo "Generated $file"
  fi
}

cache_output ngrok completion zsh "$HOME/.config/ngrok/completion.zsh"
cache_output zoxide init zsh "$HOME/.config/zoxide/init.zsh"
cache_output wtp completion zsh "$HOME/.config/wtp/completion.zsh"
cache_output wt config shell init zsh "$HOME/.config/wt/init.zsh"

# fzf: one-time install generates ~/.fzf.zsh (key bindings + completions)
if command -v fzf &>/dev/null && [ ! -f "$HOME/.fzf.zsh" ]; then
  $(brew --prefix)/opt/fzf/install --no-bash --no-fish --completion --key-bindings --no-update-rc >/dev/null 2>&1
  echo "Generated ~/.fzf.zsh"
fi

echo "Stowed ${#PKGS[@]} packages → $HOME"
