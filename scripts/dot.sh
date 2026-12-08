#!/usr/bin/env bash

# By default this repo should be in home
export DOTFILES="$HOME/dotfiles"

# Include scripts
source "./brew.sh"

case "${1:-}" in
brew)
    brew
    ;;
apply)
    cmd_apply
    ;;
edit)
    cmd_edit
    ;;
update)
    cmd_update
    ;;
help | "")
    show_help
    ;;
*)
    echo "❌ Unknown command: $1"
    show_help
    exit 1
    ;;
esac
