# Restart zsh (cleaner than re-sourcing .zshrc)
alias reload="exec zsh"

# Recursively delete `.DS_Store` files
alias cleanup="find . -type f -name '*.DS_Store' -ls -delete"

# Show/hide hidden files in Finder
alias showFiles="defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder"
alias hideFiles="defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder"

# Lazy alias
alias c='clear'
alias x='exit'
alias y='yarn'

# Open finder in current directory
alias f='open -a Finder ./'

# Directory
alias md='mkdir -p'
alias rd='rmdir'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# Directory stack
alias d='dirs -v'
alias 1='cd +1'
alias 2='cd +2'
alias 3='cd +3'
alias 4='cd +4'
alias 5='cd +5'
alias 6='cd +6'
alias 7='cd +7'
alias 8='cd +8'
alias 9='cd +9'

# Use bat
alias cat='bat'

# ls with eza
alias ls='eza'
alias lsa='eza -A'
alias lst='eza -lahF'
alias tree='eza --tree'

# Grep
alias grep='grep --color=auto'

# Git
alias g='git'
# alias ga='git add'  # clashes with forgit, disabled while testing
alias gaa='git add --all'
alias gwip='git commit -m "--wip--" --no-verify'
alias gb='git branch'
# alias gco='git checkout'  # clashes with forgit, disabled while testing
# alias gcp='git cherry-pick'  # clashes with forgit, disabled while testing
alias gcl='git clone --recurse-submodules'
alias gc='git commit'
alias gc!='git commit --amend'
alias gfo='git fetch origin'
alias gl='git log'
alias glog='git log --oneline --decorate --graph'
alias gm='git merge'
alias gpl='git pull --rebase --autostash'
alias gp='git push'
# alias grb='git rebase'  # clashes with forgit, disabled while testing
# alias grs='git reset'  # clashes with forgit, disabled while testing
alias grss='git reset --soft'
alias grv='git revert'
alias gst='git status'
# alias gwt='git worktree'  # clashes with forgit, disabled while testing
