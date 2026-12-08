# =============================================================================
# Loaded by every zsh (interactive, login, scripts). Keep it to exports.
# =============================================================================
# XDG base directories
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

# eza ignores XDG_CONFIG_HOME on macOS; point it at the stowed theme explicitly
export EZA_CONFIG_DIR="$XDG_CONFIG_HOME/eza"

# Dotfiles repo location (used by dot and the brew wrapper)
export DOTFILES="$HOME/dotfiles"

# Keep PATH entries unique, even when files are re-sourced
typeset -gU path PATH
