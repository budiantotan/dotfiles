# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal macOS dotfiles (no Linux support), managed with Homebrew + GNU Stow. The repo is **public** on GitHub — never commit secrets, tokens, or work (foodpanda/Delivery Hero) credentials, even encrypted.

The repo is mid-migration. `docs/plan.md` is the source of truth for decisions, the target `install.sh` workflow, and which pieces are done vs todo — read it before changing structure. Legacy, to be deleted: `scripts/` (nothing uses it any more), `.brewfile` (old full brew dump), `NOT-README.md` (describes the old layout). `macos/set_defaults.sh` stays and is called by `install.sh`.

**Starting a new session?** Read `docs/handoff.md` first: current state, open work, user decisions, and lessons learned from the previous session. The user's own checklist is `TODO.md`.

## Architecture

- **`install.sh`** — day-1 bootstrap, run via `bash -c "$(curl …)"`. Standalone (runs before the repo exists), bash 3.2, safe to re-run: each `step_*` function checks first and sets `STEP_STATUS=skipped`. Required steps stop the run on failure. Packages/links/git setup are delegated to `dot apply`; don't duplicate that logic here. `main` only runs when executed, so tests can `source` it and call steps directly.

- **`config/<pkg>/`** — one stow package per tool; contents mirror `$HOME` (e.g. `config/zsh/.config/zsh/…`, `config/vscode/Library/Application Support/Code/User/…`). Stow dir is `config/`, target is `$HOME`.
- **`profiles/{common,work,personal}/`** — each has a `Brewfile` (packages, casks, taps, `vscode "…"` extensions) and a `stow.list` (which `config/` packages to link). A machine uses `common` + its own profile, plus an optional `Brewfile.local` at the repo root: machine-only packages (e.g. internal work tools), gitignored like `.env`, read by `dot apply`/`dot track` and offered as `[l]ocal` by the brew wrapper.
- **`.env`** (gitignored) — `DOTFILES_PROFILE=<profile>`, one per machine. Parsed with `sed`, never `source`d.
- **Theme** — Catppuccin Mocha (mauve accent) in every tool, using official Catppuccin ports where they exist. `docs/theme.md` maps each tool to its theme file; keep it updated when theming a new tool.
- **`config/bin/.local/bin/dot`** — the day-2 helper (bash). Subcommands: `adopt`, `remove`, `apply`, `track`. It deliberately does not wrap single git/brew commands.
- **`config/brew/.config/brew/brew.zsh`** — interactive-only zsh `brew()` wrapper. After a successful `install`/`tap` it asks common/profile/skip and runs `brew bundle add`. After `uninstall`/`untap` it runs `brew bundle remove` on whichever Brewfile contains the entry. Bypass with `command brew` or `BREW_NO_TRACK=1`.
- **Git** — shared settings (delta pager, difftastic aliases, VS Code/Meld tools) live in `config/git/.config/git/config`, global excludes in `config/git/.config/git/ignore`. `~/.gitconfig` stays machine-local (identity, GPG signing) and outside the repo; it must exist so `git config --global` never writes into the stowed file (`dot apply` creates a stub).
- **Hooks** — `.githooks/pre-commit` runs gitleaks on staged changes (the repo is public). `dot apply` sets `core.hooksPath=.githooks` for this clone.
- **Secrets (planned)** — sops + age in a separate private repo cloned to `secrets/` (gitignored). See `docs/plan.md`.

### Stow folding
`dot` runs stow with `--no-folding` (see `stow_cmd`): it creates real directories and links each file, so files an app writes next to its config (state, caches, tokens such as gh's `hosts.yml`) land in `$HOME`, never in the repo. Packages in `FOLD_PACKAGES` get a single directory symlink instead; only `karabiner` needs this (it replaces `karabiner.json` atomically). Running plain `stow` by hand would fold directories again, so always link through `dot`.

### `dot` implementation rules
- Must run under macOS `/bin/bash` 3.2. On a fresh machine `install.sh` calls `dot apply` before Homebrew's bash exists. That means no associative arrays, no `mapfile`, no `${var,,}`, and guard empty-array expansion with `${arr[@]+"${arr[@]}"}`.
- Every filesystem mutation goes through `run` so that `--dry-run` works.
- Prompts go through `ask`, which reads `/dev/tty` and falls back to stdin, so answers can be piped in tests.
- Never use `stow --adopt`: it overwrites repo files. `adopt` does `mv` + `stow --restow`, and rolls back on failure.
- `apply` moves conflicting real files to `~/.dotfiles-backup/<timestamp>/` before stowing.

## Commands

```bash
dot apply --dry-run          # preview: brew bundle check + stow simulation, no changes
dot apply [--no-brew]        # brew bundle install (common+profile), stow all stow.list packages, mise install
dot adopt <path>... [--as <pkg>] [--common|--profile]
dot remove <pkg> [--keep] [--yes]
dot track [--list]           # reconcile installed formulae/casks/taps/VS Code extensions with Brewfiles

shellcheck install.sh config/bin/.local/bin/dot config/borders/.config/borders/bordersrc .githooks/pre-commit macos/set_defaults.sh   # must stay clean (.shellcheckrc)
bash -n config/bin/.local/bin/dot        # syntax check
./install.sh --dry-run                   # every step should report skipped/what it would do on a set-up machine
gitleaks git . --redact && gitleaks dir . --redact   # full secret scan (history + working tree)
zsh -n config/brew/.config/brew/brew.zsh
```

Before `config/bin` is linked, `dot` is at `~/dotfiles/config/bin/.local/bin/dot`.

### Testing `dot` without touching the real `$HOME`
Copy the repo into a scratch home and run with a clean environment. A clean environment matters because the user's zsh hooks (mise, eza aliases) otherwise interfere:

```bash
S=<scratch dir>; mkdir -p $S/home $S/bin && cp -R ~/dotfiles $S/home/dotfiles
echo DOTFILES_PROFILE=work > $S/home/dotfiles/.env
for t in stow git perl; do ln -s "$(command -v $t)" $S/bin/$t; done
env -i HOME=$S/home DOTFILES=$S/home/dotfiles PATH=$S/bin:/usr/bin:/bin /bin/bash --noprofile --norc -c '
  echo p | $DOTFILES/config/bin/.local/bin/dot adopt ~/.config/foo'
```
Test the brew wrapper with a stub `brew` script on `PATH` that forwards only `bundle` to `/opt/homebrew/bin/brew`. Run it under `script -q /dev/null zsh -f -i -c …`, because `read -k1` needs a tty and the input must arrive after the prompt.

## SketchyBar

`config/sketchybar` is the active config (older variants were removed). Its own `README.md` documents its architecture and conventions: tokens from `theme/tokens.lua`, `lib/shell.lua` for commands, and never `os.execute`/`io.popen` in handlers. Tests:

```bash
cd config/sketchybar/.config/sketchybar && lua tests/run.lua
```
