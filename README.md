## This is a repository of useful "dot files" for unix.

Dotfiles are managed via GNU Stow.  The `home/` directory contains per-package
subdirectories (`shell/`, `git/`, `node/`, `opencode/`, …).  Running `setup.sh`
symlinks each package's files into `~/`:

`./setup.sh`

### OpenCode Agents and Skills

This repository includes OpenCode agents and skills for AI-assisted development:

- **Agents**: Located in `home/opencode/.config/opencode/agents/`, stowed to `~/.config/opencode/agents/`
- **Skills**: Shared skills live in `home/agents/.agents/skills/` (the single source of
  truth, stowed to `~/.agents/skills/`); both pi and opencode read that directory
  natively, and `setup_links.sh` symlinks each skill into `~/.claude/skills/` for
  Claude Code. The opencode package carries no skills dir — `agent-browser`/`find-skills`
  are CLI-installed by `setup_skills.sh` (see [AGENTS.md](AGENTS.md)).
- **Commands**: Shared slash commands live in `home/agents/.agents/commands/` (stowed to
  `~/.agents/commands/`); `setup_links.sh` symlinks each into `~/.claude/commands/`,
  `~/.pi/agent/prompts/`, and `~/.config/opencode/commands/`. Use only `description` /
  `argument-hint` frontmatter and `$ARGUMENTS` (no `$1`, `` !`cmd` ``, or `@file`) so they
  work in all three. opencode-only commands stay in `home/opencode/.config/opencode/commands/`.

The skill directory includes:

| Skill | Description |
|-------|-------------|
| `agent-browser` | Browser automation via CLI |
| `find-skills` | Discover and install skills from the ecosystem |
| `find-docs` | Fetch current library documentation |
| `docx` | Word document creation, editing, and analysis |
| `pdf` | PDF processing, form filling, and extraction |
| `pptx` | PowerPoint creation and editing |
| `xlsx` | Excel creation with formula support |
| `webapp-testing` | Playwright-based web app testing |
| `theme-factory` | 10 curated color/font themes for any artifact |
| `frontend-design` | Production-grade UI design guidance |
| `serena` | Semantic code intelligence via LSP |
| `gh-grep` | Search real-world code on GitHub |
| `curl-cffi` | Impersonated web fetch |

Skills with Python scripts (docx, pdf, pptx, xlsx, webapp-testing) reference shared
office tooling via a git submodule at
`home/agents/.agents/skills/_shared/anthropics-skills/`.

To update the ported skills from upstream:

```bash
cd home/agents/.agents/skills/_shared/anthropics-skills && git pull
```

For details on the architecture and available skills, see [AGENTS.md](AGENTS.md).

### Package release age

Bun and npm reject package releases newer than seven days. Bun reads this from
`home/bun/.bunfig.toml`; npm gets the equivalent tracked setting from
`home/shell/.coreenv` because npm's user config is redirected to the gitignored
`~/.npmrc.secrets` for authentication.

To install some of the basics (required by .bashrc), run:

`install.sh`

## How to setup a new Ubuntu server

### Step 1.

Login as root and create a new user with `sudo` permissions. From [these instructions](https://www.digitalocean.com/community/tutorials/initial-server-setup-with-ubuntu-16-04)

```bash
export USER=tianhuil

mkdir -p /home/$USER/.ssh
touch /home/$USER/.ssh/authorized_keys
cp /root/.ssh/authorized_keys /home/$USER/.ssh/authorized_keys  # or perhaps copy from root
useradd -d /home/$USER $USER
usermod -aG sudo $USER

chown -R $USER:$USER /home/$USER/
chmod 700 /home/$USER/.ssh
chmod 644 /home/$USER/.ssh/authorized_keys
```

Disable password authentication

```bash
sudo nano /etc/ssh/sshd_config
```

by setting

```
PasswordAuthentication no
PubkeyAuthentication yes
ChallengeResponseAuthentication no
```

and then running

```bash
systemctl reload sshd
```

You should ssh into the server as `tianhuil` to check that this worked correctly.

This might be a useful command while working as root

```bash
su - $USER
```

### Step 2.

Disable password for quick sudo

```
passwd -d $USER  # Disable password for quick sudo
```

To test this, run the following as `tianhuil`:

```bash
sudo ls /root/
```

**Note:** If the above was insufficient, try following [this recommendation](https://askubuntu.com/questions/930944/how-to-disable-all-permissions-and-sudo-password-requirements) and [this one](https://askubuntu.com/questions/675379/how-to-disable-the-password-prompts) by running `sudo visudo` and changing this line

```
%sudo   ALL=(ALL:ALL) ALL
```

to this line

```
%sudo  ALL=(ALL) NOPASSWD:ALL
```

This disables passwords for users in the sudo group.

### Step 3.

Set bash as the default shell by adding it to **the last field** of the `$USER` line in `/etc/passwd`
(here's a sample `tianhuil:x:1000:1000::/home/tianhuil:/bin/bash`).

### Step 4.

SSH in as `$USER` and `git clone` dotfiles and run the commands in the first section:

```
git clone https://github.com/tianhuil/dotfiles.git
```

### Step 5.

Setup SSH key for github: (following [these instructions](https://help.github.com/articles/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent/))

```
ssh-keygen -t rsa -b 4096 -C "tianhuil@cs.princeton.edu"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_rsa
```

Then copy the contents of `cat ~/.ssh/id_rsa.pub` from the screen to [your settings page](https://github.com/settings/keys)

### Step 6.

Mount a volume from the DO dashboard. It is mounted in `/mnt/xxx` where `xxx` is the name of the volume.

### Step 7.

Setup the firewall using `ufw` using [these instructions](https://hackernoon.com/understanding-ufw-8d70d5d8f9d2).
For more permissvie instructions, check out [these instructions](https://www.digitalocean.com/community/tutorials/how-to-setup-a-firewall-with-ufw-on-an-ubuntu-and-debian-cloud-server).

Check that the firewall is currently inactive

```bash
sudo ufw status
```

and then configure the wirewall to only allow basic web server access

```bash
sudo ufw default deny incoming
sudo ufw default deny outgoing
sudo ufw default deny routed
sudo ufw limit ssh
sudo ufw allow svn
sudo ufw allow git
sudo ufw allow out http
sudo ufw allow in http 
sudo ufw allow out https
sudo ufw allow in https
sudo ufw allow out 53
sudo ufw logging on
```

Finally, enable the firewall and see the reuslts

```bash
sudo ufw enable
sudo ufw status verbose
```

### Step 8.

Install zsh and oh-my-zsh ([tutorial](https://www.howtoforge.com/tutorial/how-to-setup-zsh-and-oh-my-zsh-on-linux/#step-install-and-configure-zsh)).
