load_profile() {
    local env_file="$ROOT/.env"

    if [[ ! -f "$env_file" ]]; then
        echo "❌ .env not found."
        echo "Copy .env.example to .env and configure your profile."
        exit 1
    fi

    source "$env_file"

    if [[ -z "${DOTFILES_PROFILE:-}" ]]; then
        echo "❌ DOTFILES_PROFILE is not set in .env."
        exit 1
    fi

    PROFILE_DIR="$ROOT/profiles/$DOTFILES_PROFILE"
    BREWFILE="$PROFILE_DIR/Brewfile"
    STOW_LIST="$PROFILE_DIR/stow.list"

    [[ -d "$PROFILE_DIR" ]] || {
        echo "❌ Profile '$DOTFILES_PROFILE' does not exist."
        exit 1
    }

    [[ -f "$BREWFILE" ]] || {
        echo "❌ Missing Brewfile: $BREWFILE"
        exit 1
    }

    [[ -f "$STOW_LIST" ]] || {
        echo "❌ Missing stow.list: $STOW_LIST"
        exit 1
    }

    export PROFILE_DIR BREWFILE STOW_LIST

    echo "✅ Profile loaded: $DOTFILES_PROFILE"
}
