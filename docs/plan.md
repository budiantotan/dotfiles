# Dotfiles bootstrap plan

## Decisions

| Topic | Decision |
|---|---|
| Day 1 | `install.sh` — standalone, run via `bash -c "$(curl …)"`, HTTPS only until the SSH step |
| Day 2+ | `dot` (`config/bin/.local/bin/dot`) — helpers only; use git/brew directly for the rest |
| Packages | `profiles/{common,<profile>}/Brewfile`, kept in sync by the `brew` zsh wrapper (asks common/profile/skip) and `dot track` |
| Configs | GNU stow with `--no-folding` (per-file links), packages in `config/`, enabled via `profiles/*/stow.list`. Only Karabiner gets a directory link |
| Profiles | Yes — `common` + `work` / `personal`; selected per machine in `.env` (gitignored) |
| Git | Shared config in `config/git` (delta pager, difftastic aliases, modern defaults); identity and signing stay in a machine-local `~/.gitconfig` |
| Theme | Catppuccin Mocha (mauve accent) everywhere, official ports first — map in `docs/theme.md` |
| Runtimes | mise — node lts, python 3.13, pnpm, yarn 4. Homebrew only for CLI apps and casks |
| Safety | Public repo — gitleaks pre-commit hook (`.githooks`), shellcheck clean, app state kept out of the repo |
| Secrets | sops + age in a **separate private repo**, cloned to `~/dotfiles/secrets/` (gitignored); age key backed up in Bitwarden. No work credentials in either repo. |
| Platform | macOS only |

## Layout

```
dotfiles/
├── install.sh                       # day 1 bootstrap (safe to re-run; --dry-run, --yes, --profile)
├── profiles/{common,work,personal}/{Brewfile,stow.list}
├── config/<pkg>/…                   # stow packages, mirrored into $HOME
│   ├── bin/.local/bin/dot           # day-2 helper
│   ├── brew/.config/brew/brew.zsh   # brew wrapper
│   └── git/.config/git/{config,ignore}
├── macos/set_defaults.sh
├── docs/{plan,theme}.md
├── .githooks/pre-commit             # gitleaks
├── .shellcheckrc
├── secrets/                         # private sops repo (not tracked here)
└── .env                             # DOTFILES_PROFILE=<profile> (not tracked)
```

## install.sh workflow

```
 0. preflight: macOS, sudo once + keep-alive, flags (--profile, --yes)
 1. Xcode CLT (gives git)
 2. Rosetta (arm64, optional)
 3. Homebrew (NONINTERACTIVE=1) + shellenv
 4. git clone https://github.com/budiantotan/dotfiles  (or pull --ff-only)
 5. choose profile → .env
 6. ~/dotfiles/config/bin/.local/bin/dot apply
    (brew bundle + stow + ~/.gitconfig stub + repo hooks + mise install)
 7. git identity → ~/.gitconfig (name, email, signing key)
 8. SSH key (ed25519, Keychain) → gh auth login --web → gh ssh-key add
    → git remote set-url origin git@github.com:… → ssh -T check
 9. secrets: bw login → age key → ~/.config/sops/age/keys.txt (600)
    → clone private secrets repo → dot secret render
10. macOS defaults (macos/set_defaults.sh)
11. summary + manual checklist (App Store, Karabiner/OmniWM permissions,
    log out for key repeat / Spaces, brew services start sketchybar/borders)
```

## Status

| Item | Status |
|---|---|
| `dot adopt / remove / apply / track` | ✅ done |
| `brew` wrapper (install/uninstall/tap/untap → Brewfile) | ✅ done |
| Stow `--no-folding` (app state never lands in the repo) | ✅ done |
| VS Code settings, keybindings, snippets + extensions in Brewfile | ✅ done |
| mise runtimes | ✅ done |
| Catppuccin Mocha across all themed tools (`docs/theme.md`) | ✅ done |
| Git: adopted config, delta, difftastic, forgit, modern defaults | ✅ done |
| Tooling: yq, shellcheck, gitleaks, k9s, difftastic, JankyBorders | ✅ done |
| gitleaks pre-commit hook, `.shellcheckrc` | ✅ done |
| fzf helpers: `fkill`, `fport` | ✅ done |
| `install.sh` (steps 0–11 above; secrets step skips until the repo exists) | ✅ done |
| `Brewfile.local` (machine-only packages, gitignored) in `dot apply/track` + brew wrapper | ✅ done |
| Secrets: private repo + `dot secret edit\|add\|render\|rotate-keys` | todo |
| `dot doctor` — broken links, unlinked packages, .env check | todo |
| `dot cleanup` — `brew bundle cleanup` against common+profile | todo |
| `dot move <pkg> common\|<profile>` — move a Brewfile entry | todo |
| `dot status` — per-package link state | todo |
| `dot defaults` — re-apply macOS defaults | todo |
| Brewfile triage with `dot track`; move work-only items to `profiles/work` | todo |
| CI (GitHub Actions: shellcheck, dot sandbox test, SketchyBar tests) | todo |
| README with the one-line install command; delete `scripts/`, `NOT-README.md`, `.brewfile`, `.stowrc` | todo |
