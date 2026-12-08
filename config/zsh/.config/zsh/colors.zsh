# =============================================================================
# Catppuccin Mocha palette: https://github.com/catppuccin/palette
#
# Shared colours for tools configured from the shell (fzf, your own scripts).
# Tools with their own config files use official Catppuccin ports instead;
# see docs/theme.md.
#
# Plain variables, deliberately not exported: values are expanded where they
# are used (e.g. FZF_DEFAULT_OPTS at shell startup), so child processes don't
# need them. Scripts that do can source this file; it is valid bash and zsh:
#   source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/colors.zsh"
# =============================================================================

# Accents
CTP_ROSEWATER="f5e0dc"
CTP_FLAMINGO="f2cdcd"
CTP_PINK="f5c2e7"
CTP_MAUVE="cba6f7"
CTP_RED="f38ba8"
CTP_MAROON="eba0ac"
CTP_PEACH="fab387"
CTP_YELLOW="f9e2af"
CTP_GREEN="a6e3a1"
CTP_TEAL="94e2d5"
CTP_SKY="89dceb"
CTP_SAPPHIRE="74c7ec"
CTP_BLUE="89b4fa"
CTP_LAVENDER="b4befe"

# Text
CTP_TEXT="cdd6f4"
CTP_SUBTEXT1="bac2de"
CTP_SUBTEXT0="a6adc8"

# Overlays
CTP_OVERLAY2="9399b2"
CTP_OVERLAY1="7f849c"
CTP_OVERLAY0="6c7086"

# Surfaces
CTP_SURFACE2="585b70"
CTP_SURFACE1="45475a"
CTP_SURFACE0="313244"

# Base
CTP_BASE="1e1e2e"
CTP_MANTLE="181825"
CTP_CRUST="11111b"

# =============================================================================
# Semantic roles
# =============================================================================
# Scripts should use these, so a theme change only edits this block.
# Ports that mirror an official Catppuccin config (fzf) keep the raw CTP_* names.
THEME_ACCENT=$CTP_MAUVE
THEME_FG=$CTP_TEXT
THEME_MUTED=$CTP_OVERLAY0
THEME_BG=$CTP_BASE
THEME_SURFACE=$CTP_SURFACE0
THEME_SUCCESS=$CTP_GREEN
THEME_WARNING=$CTP_YELLOW
THEME_ERROR=$CTP_RED
THEME_INFO=$CTP_BLUE

# =============================================================================
# Format helpers
# =============================================================================
# This file defines the storage format (bare hex), so it also owns converting
# out of it. Consumers should not hand-assemble colour strings.
#
#   ctp_hex  "$THEME_ACCENT"    -> #cba6f7      CSS-style, fzf, most configs
#   ctp_argb "$CTP_MAUVE"      -> 0xffcba6f7
#   ctp_argb "$CTP_CRUST" 80   -> 0xcc11111b    ...at 80% opacity
#   ctp_rgb  "$CTP_MAUVE"      -> 203,166,247   anything wanting decimals

ctp_hex() {
    printf '#%s' "$1"
}

ctp_argb() {
    printf '0x%02x%s' "$(((${2:-100} * 255) / 100))" "$1"
}

ctp_rgb() {
    printf '%d,%d,%d' "0x${1:0:2}" "0x${1:2:2}" "0x${1:4:2}"
}
