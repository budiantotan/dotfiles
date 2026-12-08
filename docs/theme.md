# Theme: Catppuccin Mocha

Every tool uses [Catppuccin Mocha](https://catppuccin.com/palette) with the **mauve** accent.
Prefer the official port for a tool (<https://catppuccin.com/ports>) over hand-written colours.

## Where each tool gets its theme

| Tool | File | Source |
|---|---|---|
| Ghostty (sets the 16 ANSI colours every CLI tool inherits) | `config/ghostty/.config/ghostty/config` | built-in `Catppuccin Mocha` |
| VS Code | `config/vscode/…/settings.json` (`workbench.colorTheme`) | `catppuccin.catppuccin-vsc` extension |
| Starship | `config/starship/.config/starship.toml` (`[palettes.catppuccin_mocha]`) | catppuccin/starship |
| bat (also fzf previews) | `config/bat/.config/bat/config` | built-in `Catppuccin Mocha` |
| delta (git pager) | `config/git/.config/git/config` (`delta.syntax-theme`) | built-in `Catppuccin Mocha` |
| fzf | `config/fzf/.config/fzf/config.zsh` (built from `colors.zsh`) | catppuccin/fzf |
| zsh-syntax-highlighting | `config/zsh/.config/zsh/themes/catppuccin_mocha-zsh-syntax-highlighting.zsh` | catppuccin/zsh-syntax-highlighting |
| eza | `config/eza/.config/eza/theme.yml` (needs `EZA_CONFIG_DIR`, set in `.zshenv`) | catppuccin/eza (mauve) |
| lazygit | `config/lazygit/.config/lazygit/config.yml` | catppuccin/lazygit (mauve) |
| k9s | `config/k9s/.config/k9s/skins/catppuccin-mocha.yaml`, selected in `config.yaml` | catppuccin/k9s |
| btop | `config/btop/.config/btop/themes/catppuccin_mocha.theme` + `btop.conf` | catppuccin/btop |
| yazi | `config/yazi/.config/yazi/theme.toml` + `Catppuccin-mocha.tmTheme` | catppuccin/yazi (mauve), catppuccin/bat |
| JankyBorders | `config/borders/.config/borders/bordersrc` (hard-coded: mauve active, surface1 inactive) | hand-maintained |
| SketchyBar | `config/sketchybar/.config/sketchybar/theme/colors.lua` → `tokens.lua` | hand-maintained |
| OmniWM bar (if used) | Settings → Styles & Widgets → Palette → `catppuccin` (dark = Mocha) | built-in |
| Shell-configured tools and your scripts | `config/zsh/.config/zsh/colors.zsh`: raw palette `$CTP_*`, semantic roles `$THEME_*` (accent, fg, muted, bg, surface, success, warning, error, info), helpers `ctp_hex`/`ctp_rgb`/`ctp_argb`. Not exported; scripts `source` it (valid bash and zsh) | hand-maintained |

## Palette

| Name | Hex | | Name | Hex |
|---|---|---|---|---|
| Rosewater | `#f5e0dc` | | Text | `#cdd6f4` |
| Flamingo | `#f2cdcd` | | Subtext1 | `#bac2de` |
| Pink | `#f5c2e7` | | Subtext0 | `#a6adc8` |
| **Mauve** (accent) | `#cba6f7` | | Overlay2 | `#9399b2` |
| Red | `#f38ba8` | | Overlay1 | `#7f849c` |
| Maroon | `#eba0ac` | | Overlay0 | `#6c7086` |
| Peach | `#fab387` | | Surface2 | `#585b70` |
| Yellow | `#f9e2af` | | Surface1 | `#45475a` |
| Green | `#a6e3a1` | | Surface0 | `#313244` |
| Teal | `#94e2d5` | | Base | `#1e1e2e` |
| Sky | `#89dceb` | | Mantle | `#181825` |
| Sapphire | `#74c7ec` | | Crust | `#11111b` |
| Blue | `#89b4fa` | | | |
| Lavender | `#b4befe` | | | |
