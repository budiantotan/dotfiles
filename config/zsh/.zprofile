# =============================================================================
# Login shells (every new terminal tab on macOS, and the environment VS Code reads)
# =============================================================================
# Homebrew: PATH, MANPATH, HOMEBREW_PREFIX, ...
eval "$(/opt/homebrew/bin/brew shellenv)"

# mise shims for login shells, so GUI apps (VS Code) and scripts see mise tools.
# Interactive shells replace these with full activation in .zshrc.
eval "$(mise activate zsh --shims)"

# Expose XDG dirs to launchd so GUI apps and background services use them too
launchctl setenv XDG_CONFIG_HOME "$XDG_CONFIG_HOME"
launchctl setenv XDG_DATA_HOME "$XDG_DATA_HOME"
launchctl setenv XDG_STATE_HOME "$XDG_STATE_HOME"
launchctl setenv XDG_CACHE_HOME "$XDG_CACHE_HOME"
