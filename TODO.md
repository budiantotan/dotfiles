# Dotfiles TODO

## Must do

- [ ] **Commit and push** everything, including the restored `.gitignore` (`.env`, `/secrets/` protection).
      Until this is pushed, the `curl` install command gets the old, broken `install.sh`.
      The gitleaks pre-commit hook scans the commit automatically.
- [ ] **Fix the gh alias** `pr release-tag`: in `config/gh/.config/gh/config.yml` line 14,
      change `grep "$COMMIT"` to `grep "$hash"`.
- [ ] **Homebrew SSL certificate warning**: run the `sudo …/emudhra_certificates.rb` command printed by `brew doctor`
      (background: https://support.apple.com/en-us/149555).
- [ ] **Package upkeep**
  - [ ] Uninstall or replace the deprecated `chromium` cask
  - [ ] `brew upgrade`
  - [ ] Update Command Line Tools (`brew doctor` prints the steps)

## Activate today's changes

- [ ] **Restart Ghostty** (or `Cmd+Shift+,`) for the new font and left-Option-as-Alt.
- [ ] **VS Code**
  - [ ] Delete the "Personal" profile: Command Palette → *Profiles: Delete Profile* → Personal
  - [ ] Then turn off Settings Sync: Accounts menu → *Settings Sync: Turn Off*
- [ ] *(Optional)* **Fast key repeat on this Mac**, then log out:
      ```bash
      defaults write -g KeyRepeat -int 2; defaults write -g InitialKeyRepeat -int 15; defaults write -g ApplePressAndHoldEnabled -bool false
      ```

## When you have time

- [ ] **Try forgit** (`ga`, `gd`, `glo`, `gso`, `gdft`, `gsoft`, …), then decide on the 6 commented-out aliases
      in `config/zsh/.config/zsh/aliases.zsh` (`ga`, `gco`, `gcp`, `grb`, `grs`, `gwt`):
  - keep forgit's → delete the commented lines
  - keep yours → uncomment and rename forgit's in `forgit.zsh` (e.g. `export forgit_add=gfa`)
  - forgit only via `git forgit …` → `FORGIT_NO_ALIASES=1`
- [ ] **Brewfile triage**: run `dot track` (44 untracked, 8 missing) and move work-only items to `profiles/work/Brewfile`.

## Decide (then tell Claude)

- [ ] Delete `scripts/`, `NOT-README.md`, `.brewfile` and add a short README with the install command?
- [ ] Pick any extras:
  - [ ] `LS_COLORS` via `vivid generate catppuccin-mocha` (colours for `ls`, `fd`, completion menu)
  - [ ] bat as `MANPAGER` (coloured man pages)
  - [ ] eza with `--icons=auto --group-directories-first`
  - [ ] fzf: `FZF_CTRL_R_OPTS` (preview + `Ctrl-Y` copy), `FZF_ALT_C_OPTS` (tree preview), fd-based `**<Tab>`
  - [ ] `Aloxaf/fzf-tab` (fzf for every Tab completion)
  - [ ] Karabiner: Caps Lock tapped alone = Escape
  - [ ] mise `trusted_config_paths = ["~/Git"]`
  - [ ] CI (GitHub Actions: shellcheck, `dot` sandbox test, SketchyBar tests)
