# =============================================================================
# ZSH Defaults
# =============================================================================
# ZSH directory stack, use d alias
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# History management
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY      # save timestamps and durations
setopt SHARE_HISTORY         # write immediately and share between open shells
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE     # commands starting with a space are not saved
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY           # show !! expansions before running them

# No typing cd every time
setopt AUTO_CD

# Allow `# comments` in interactive commands (e.g. pasted snippets)
setopt INTERACTIVE_COMMENTS

# Default PROMPT (fallback if starship fails)
PROMPT='%F{cyan} %~%f %F{%(!.red.green)}➜%f '

# =============================================================================
# Default exports
# =============================================================================
# Default editor
export EDITOR="vim"
export VISUAL="vim"

# Better performance
export ZSH_AUTOSUGGEST_USE_ASYNC=1
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40

# =============================================================================
# ZSH Functions
# =============================================================================
source "$XDG_CONFIG_HOME/zsh/colors.zsh"
source "$XDG_CONFIG_HOME/zsh/aliases.zsh"
source "$XDG_CONFIG_HOME/zsh/functions.zsh"
source "$XDG_CONFIG_HOME/zsh/completion.zsh"

# Completion: full rescan at most once a day, otherwise trust the cached dump
autoload -Uz compinit
() {
    local dump="$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
    local -a stale=($dump(N.mh+24))   # non-empty when the dump is older than 24h
    [[ -d ${dump:h} ]] || mkdir -p "${dump:h}"
    if [[ ! -s $dump ]] || (( $#stale )); then
        compinit -d "$dump" && touch "$dump"
    else
        compinit -C -d "$dump"
    fi
    # Byte-compile the dump in the background whenever it changed
    if [[ ! -s $dump.zwc || $dump -nt $dump.zwc ]]; then
        { zcompile "$dump" } &!
    fi
}

# =============================================================================
# Externals / Plugins
# =============================================================================
# Brew
source "$XDG_CONFIG_HOME/brew/env.zsh"
source "$XDG_CONFIG_HOME/brew/brew.zsh"
# HOMEBREW_PREFIX comes from `brew shellenv` in .zprofile; avoid spawning brew per shell
export BREW_PREFIX="${HOMEBREW_PREFIX:-$(brew --prefix)}"

# Catppuccin Mocha for zsh-syntax-highlighting (must be set before the plugin loads)
source "$XDG_CONFIG_HOME/zsh/themes/catppuccin_mocha-zsh-syntax-highlighting.zsh"

# forgit settings and difftastic variants (read when the plugin loads)
source "$XDG_CONFIG_HOME/zsh/forgit.zsh"

# Antidote plugin manager
export ANTIDOTE_HOME="$XDG_CACHE_HOME/antidote"
source $BREW_PREFIX/opt/antidote/share/antidote/antidote.zsh
antidote load

# FZF
source "$XDG_CONFIG_HOME/fzf/config.zsh"
source <(fzf --zsh)
bindkey '^O' fzf-cd-widget   # Ctrl-O as an extra key for fzf's Alt-C directory jump

# Starship Prompt
eval "$(starship init zsh)"

# zoxide: `z <dir>` jumps to frequent directories, `zi` picks one with fzf
eval "$(zoxide init zsh)"

# =============================================================================
# Paths
# =============================================================================
# Use GNU coreutils
export PATH="$BREW_PREFIX/libexec/gnubin:$PATH"

# Personal scripts (dot, ...)
export PATH="$HOME/.local/bin:$PATH"

# Mise: keep last so its tools take precedence over everything above
eval "$(mise activate zsh)"
