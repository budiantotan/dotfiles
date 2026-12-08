# Session handoff (2026-12-01)

For the next Claude Code session working on this repo. Read in this order:
`CLAUDE.md` (architecture, rules, commands) → `docs/plan.md` (decisions, status) →
`docs/theme.md` (theme map) → `TODO.md` (the user's own checklist). This file covers
what those don't: current state, open work, and lessons learned.

## Current state

- **Branch `main`.** The user rewrote and pushed history during the session
  (HEAD was `c43d02b` at handoff). Don't rewrite history yourself.
- **Large uncommitted change set**: `profiles/`, `config/bin` (`dot`), new stow packages
  (bat, btop, borders, eza, ghostty, git, k9s, lazygit, yazi, vscode), `install.sh`,
  `.githooks/`, `.shellcheckrc`, docs. The user will commit; don't commit unless asked.
- **`.gitignore`**: its top block (`.env`, `/secrets/`, `*.dec`, `*.local`, `.DS_Store`)
  had been lost in the user's recent commits and was restored in the working tree.
  Make sure it survives the next commit.
- **This Mac** is fully applied: `.env` = `work`, every package linked with
  `--no-folding` (Karabiner is the only directory link), mise runtimes installed,
  `core.hooksPath=.githooks` set, `~/.gitconfig` reduced to identity + GPG signing.

## Done this session

| Area | Result |
|---|---|
| Structure | `profiles/{common,work,personal}/{Brewfile,stow.list}`; old `macos/Brewfile` moved |
| `dot` | `adopt`, `remove`, `apply`, `track`; stow `--no-folding` with `FOLD_PACKAGES=karabiner` |
| `install.sh` | Rewritten: 11 idempotent steps, `--dry-run/--yes/--profile/--skip-defaults`, delegates to `dot apply` |
| Brew | zsh `brew()` wrapper prompts common/profile/skip and runs `brew bundle add/remove` |
| VS Code | settings/keybindings/snippets stowed; 46 extensions as `vscode "…"` in the common Brewfile |
| mise | node lts, python 3.13, pnpm latest, yarn 4; shims in `.zprofile`, activate last in `.zshrc` |
| Git | Shared config in `config/git` (delta pager, difftastic aliases `dft/dlog/dshow`, modern defaults); global ignore moved to `~/.config/git/ignore` |
| Tools added | yq, shellcheck, gitleaks, k9s, difftastic, JankyBorders config, forgit (antidote) |
| Theme | Catppuccin Mocha (mauve) across 14 tools; `colors.zsh` has `CTP_*` + `THEME_*` roles + `ctp_hex/rgb/argb`, not exported |
| zsh | Fixed compinit cache, `BREW_PREFIX` from `HOMEBREW_PREFIX`, history options, `INTERACTIVE_COMMENTS`; fzf helpers `fkill`, `fport` |
| macOS | `set_defaults.sh`: Spaces fix for OmniWM (`spans-displays false`), no `killall Terminal`, key repeat |
| Safety | gitleaks pre-commit hook; repo history + tree scanned clean; shellcheck clean on all bash scripts |
| Removed | direnv (nothing to migrate), asdf, Homebrew pnpm/yarn, aerospace config, deprecated taps |

## User decisions to respect

- Profiles: yes (`common` + `work`/`personal`). macOS only. Linux out of scope.
- Secrets: sops + age in a **separate private repo**, cloned to `secrets/`. No work credentials in this public repo.
- `dot` is separate from `install.sh` and only holds multi-step helpers, not aliases for single commands.
- Brew wrapper monkey-patch is wanted, and asks where each new package goes.
- Theme: Catppuccin Mocha everywhere, official ports first. `colors.zsh` stays as the shared palette for shell-configured tools; JankyBorders uses hard-coded hex (only 1 token).
- GNU coreutils first in interactive `PATH` is deliberate. Keep `projectManager.git.baseFolders` in VS Code.
- forgit: the 6 clashing aliases in `aliases.zsh` are commented out while the user tests. Don't delete or restore them without asking.
- Yarn: Berry (`yarn = "4"`). direnv: dropped; use mise `[env]` if ever needed.
- VS Code "Personal" profile: merge into Default (the user deletes it in the UI).

## Open work for Claude

Ordered by what the user is likely to ask for next. Items marked *awaiting* need a user decision first (see `TODO.md` → Decide).

1. *Awaiting:* delete `scripts/`, `NOT-README.md`, `.brewfile`, `.stowrc`; write a README with the install one-liner.
2. *Awaiting:* extras list: vivid `LS_COLORS`, bat `MANPAGER`, eza icons, fzf `CTRL_R`/`ALT_C` opts and fd `**<Tab>`, fzf-tab, Karabiner caps-tap Escape, mise `trusted_config_paths`, CI.
3. Secrets: create the private sops repo workflow, `dot secret edit|add|render|rotate-keys`, and fill `step_secrets` in `install.sh`.
4. Remaining `dot` commands: `doctor`, `cleanup`, `move`, `status`, `defaults` (spec in `docs/plan.md`).
5. Brewfile: help the user triage `dot track` output; split work-only items into `profiles/work`.
6. CI: GitHub Actions macOS job running shellcheck, the `dot` sandbox test from `CLAUDE.md`, and `lua tests/run.lua` for SketchyBar.

## Untested or uncertain

- `install.sh` on a genuinely fresh Mac: Command Line Tools, Rosetta, Homebrew install, `gh auth login`, SSH key upload. Only dry runs and sandboxed clone/profile/apply were tested.
- btop: unknown whether it keeps `btop.conf` as a symlink when it rewrites the file on exit.
- k9s: the skin loads from the right path, but k9s was never started against a cluster.
- OmniWM: a future release moves from `settings.toml` to `settings.luau`; adopt the new file then.

## Lessons learned (save yourself time)

- **Permissions:** `config/gh/.config/gh/` is denied to Claude; the user edits it. Don't print `.env` or the environment (`env`); those commands get blocked.
- **Test in a sandbox**, never against the real `$HOME`: copy the repo into the scratchpad and run with `env -i HOME=… PATH=…`. The user's zsh hooks (mise, eza aliases) break tests run in a normal shell. `rm -rf "$VAR"` is blocked by a safety check; use literal scratchpad paths.
- **`set -e` traps:** `[[ … ]] && cmd` as the last command of a loop or function returns non-zero and kills `dot`. Use `if` blocks. Run shellcheck after every edit.
- **Concurrent edits:** other sessions and the user edit files while you work. Re-read before writing; the Write tool refuses stale files.
- **Brew in Claude's shell:** the zsh `brew()` wrapper isn't active there; track packages with `brew bundle add --file=profiles/<scope>/Brewfile <pkg>`. Homebrew auto-removes orphaned dependencies on uninstall (it removed `usage` twice; harmless).
- **Tool quirks found:**
  - eza ignores `XDG_CONFIG_HOME` on macOS → `EZA_CONFIG_DIR` is set in `.zshenv`.
  - Ghostty's `+list-fonts` only shows monospaced families; macOS still has "JetBrainsMono Nerd Font" (VS Code and SketchyBar use it). Ghostty uses the "… Mono" variant.
  - Git reads `~/.config/git/config` *before* `~/.gitconfig`, so `~/.gitconfig` wins on conflicts. `~/.gitconfig` must exist or `git config --global` writes into the repo.
  - difftastic can't be a pager. forgit's `gdft`/`gsoft` set `GIT_EXTERNAL_DIFF` only for those commands; `glo` previews can't use difftastic.
  - lazygit 0.64 uses `git.diffRenderers` (old `paging` is gone).
  - `starship config` with no arguments opens an editor and hangs; use `starship prompt` to test.
  - Plain `stow` from the repo root reads `.stowrc` and folds directories again; always link through `dot`.
- **Verification commands** are listed in `CLAUDE.md` → Commands. Before saying something works, run them.
