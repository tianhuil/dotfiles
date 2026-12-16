---
name: dotfiles-architecture
description: Deploying the workspace dotfiles Mirror and checking config drift. Use when adding a new stow package, running or debugging deploy-dotfiles.sh, or asking why a change has not reached $HOME. The Mirror, Host Clone, Stow layout and edit workflow are in dotfiles/AGENTS.md.
---

# Dotfiles Architecture

Mirror, Host Clone, Mixed Commit, the `home/` Stow root and the edit workflow are defined in `dotfiles/AGENTS.md`; read that first. This skill covers what deployment does after the commit is on `main`.

## Deployment

To run it, use the `deploy-dotfiles` skill. `deploy-dotfiles.sh` is the single-target step it wraps. It requires a clean tree and `HEAD == origin/main`, checks commits since the **Deploy Marker** (the `mirror/dotfiles` tag), runs the Mixed Commit guard, and pushes the `dotfiles/` subtree to the Mirror Remote. It then moves the Deploy Marker, fast-forwards the Host Clones, and runs their setup script (`setup.sh`, or `setup_links.sh` where there is no `setup.sh`). `--dry-run` performs the checks without pushing or updating a Host Clone.

## Setup script

`setup.sh` runs `setup_skills.sh`, then `stow`, then `setup_links.sh`, and handles steps Stow cannot express (gitconfig, cached shell init files, extension dependency installs). It sweeps dangling links left by removed files or packages. Re-run it after adding a package or file; ordinary edits to an existing file need no local Stow command.

Add a package by creating `home/<pkg>/` mirroring `$HOME` and adding `<pkg>` to `ALL_PKGS` in `setup.sh`.

## Checking drift

In the workspace, `git diff` and `git status` show uncommitted dotfiles changes. In a Host Clone, `git status` must be clean; a dirty Host Clone means someone edited through a link.
