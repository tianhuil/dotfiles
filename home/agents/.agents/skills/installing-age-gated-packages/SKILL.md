---
name: installing-age-gated-packages
description: >-
  Installs the latest version of an npm package that satisfies a release-age
  gate: bun's `minimumReleaseAge` from `~/.bunfig.toml`, or npm's
  `min-release-age` (`NPM_CONFIG_MIN_RELEASE_AGE`). Use when `bun install -g
  <package>` fails with "published within minimum release age" errors, when
  `npm install` fails with "No matching version found for <pkg>@<version> with
  a date before <date>", or when upgrading tools like opencode. Supports
  installing via pnpm too.
---

# Installing Age-Gated Packages

Release-age gates block packages published too recently: bun's
`minimumReleaseAge` and npm's `min-release-age`. This script finds the newest
version that passes bun's gate and installs it via `bun` or `pnpm`; npm's gate
is relaxed per command or per package instead (see below).

## Usage

The installer lives at `scripts/install.py` (relative to this skill's directory). Run it with `--help` to see all options:

```bash
python3 SKILL_DIR/scripts/install.py --help
```

### Install via bun (default)

```bash
python3 SKILL_DIR/scripts/install.py <package>
```

### Install via pnpm

```bash
python3 SKILL_DIR/scripts/install.py <package> --pm pnpm
```

### Example: upgrade opencode

```bash
python3 SKILL_DIR/scripts/install.py opencode-ai
```

## npm's release-age gate

npm 11.10.0+ has its own gate: `min-release-age` (days), often set as the env
var `NPM_CONFIG_MIN_RELEASE_AGE` — on this machine, `7`, set in
`home/shell/.coreenv` in the stowed dotfiles (see the comment in `~/.npmrc`).
Its error names a date, not the policy:

```
npm error notarget No matching version found for <pkg>@<version> with a date
before 12/3/2026, 4:32:26 PM.
```

The date is `now - min-release-age`. If `npm view <pkg> versions` lists the
version npm refuses, this gate is the cause. Two remedies:

- **One command** — relax the gate for a single install (env beats user and
  global config; the policy stays untouched):
  ```bash
  NPM_CONFIG_MIN_RELEASE_AGE=0 npm install <pkg>@<version>
  ```
- **One package** — exempt it by name with `min-release-age-exclude`
  (npm 11.17.0+; accepts a flag, or a `min-release-age-exclude[]=<name>` line
  in the project `.npmrc`):
  ```bash
  npm install --min-release-age-exclude=<pkg> <pkg>@<version>
  ```

Override only for something you just published yourself or otherwise need
immediately; the policy is deliberate supply-chain protection against
compromised fresh releases. If `before` and `min-release-age` are both set in
the same source, `before` wins. `npm audit fix` respects the gate too and
exits non-zero rather than installing a too-new fix.

## How it works (bun/pnpm script)

1. Reads `minimumReleaseAge` (seconds) from `~/.bunfig.toml`. If absent, installs the latest version directly.
2. Queries `npm view <package> time --json` for every version's publish time.
3. Picks the newest version older than `now - minimumReleaseAge`.
4. Installs `<package>@<version>` globally with the chosen package manager.

## Fallback one-liner (no script access)

When you cannot reach `scripts/install.py`, this inline command achieves the same result for a hard-coded 7-day (604800s) gate:

```bash
python3 -c "
import json, subprocess, time, datetime
d=json.loads(subprocess.run(['npm','view','opencode-ai','time','--json'],capture_output=True,text=True).stdout)
c=time.time()-604800
v=sorted([(v,t) for v,t in d.items() if t!='unpublished' and datetime.datetime.fromisoformat(t.replace('Z','+00:00')).timestamp()<c],key=lambda x:x[1])[-1][0]
subprocess.run(['bun','install','-g',f'opencode-ai@{v}'])
"
```
