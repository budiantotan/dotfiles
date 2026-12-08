# =============================================================================
# forgit: interactive git with fzf (https://github.com/wfxr/forgit)
# Loaded before antidote. Default aliases (ga, gd, glo, gso, gcb, ...) render
# diffs with delta; gdft / gsoft render them with difftastic instead.
# =============================================================================

# delta in fzf previews: size output to the preview pane (forgit evals this at
# preview time). Outside previews delta detects the width itself.
export FORGIT_PAGER='delta --paging=never ${FZF_PREVIEW_COLUMNS:+--width=$FZF_PREVIEW_COLUMNS}'

# difftastic can't read a unified diff from a pipe, so it runs as git's external
# diff, and only for these two commands (plain `git diff` keeps using delta).
_forgit_difft='difft --color=always ${FZF_PREVIEW_COLUMNS:+--width=$FZF_PREVIEW_COLUMNS}'

# Interactive diff viewer, difftastic flavour (like gd)
gdft() {
    GIT_EXTERNAL_DIFF=$_forgit_difft FORGIT_DIFF_PAGER=cat \
        "$FORGIT" diff "$@"
}

# Interactive show viewer, difftastic flavour (like gso)
gsoft() {
    GIT_EXTERNAL_DIFF=$_forgit_difft FORGIT_SHOW_PAGER=cat FORGIT_SHOW_GIT_OPTS=--ext-diff \
        "$FORGIT" show "$@"
}
