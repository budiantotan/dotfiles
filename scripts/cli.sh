#!/usr/bin/env bash

# Ensure DOTFILES is set
if [[ -z "${DOTFILES:-}" ]]; then
    echo "❌ DOTFILES environment variable is not set."
    exit 1
fi

# Ensure profile is loaded
if [[ -f "$DOTFILES/.env" ]]; then
    source "$DOTFILES/.env"
else
    echo "❌ No .env found. Run bootstrap.sh first."
    exit 1
fi

source "$DOTFILES/scripts/packages.sh"

show_help() {
    echo "🚀 Dotfiles Manager"
    echo ""
    echo "Usage: dot <command> [arguments]"
    echo ""
    echo "Commands:"
    echo "  add <package>   Add a package to your personal list and install it"
    echo "  apply           Process all package lists and apply missing stow configs"
    echo "  edit            Open the dotfiles repository in your editor (\$EDITOR)"
    echo "  update          Pull latest dotfiles from git and apply"
    echo "  help            Show this help message"
}

cmd_add() {
    local pkg=$1
    if [[ -z "$pkg" ]]; then
        echo "❌ Please provide a package name. Usage: dot add <package>"
        exit 1
    fi

    local list_file="$DOTFILES/profiles/$DOTFILES_PROFILE/packages.list"
    
    # Check if it already exists in common or personal
    if grep -q "^$pkg$" "$DOTFILES/profiles/common/packages.list" 2>/dev/null || \
       grep -q "^$pkg$" "$list_file" 2>/dev/null; then
        echo "✅ $pkg is already in your package lists."
    else
        echo "$pkg" >> "$list_file"
        echo "📝 Added $pkg to $list_file"
    fi

    # Run the installation logic for this single package
    install_package "$pkg"
}

cmd_apply() {
    echo "🔄 Applying dotfiles state..."
    process_package_list "$DOTFILES/profiles/common/packages.list"
    process_package_list "$DOTFILES/profiles/$DOTFILES_PROFILE/packages.list"
    echo "✅ Apply complete."
}

cmd_edit() {
    local editor="${EDITOR:-vim}"
    cd "$DOTFILES" && $editor .
}

cmd_update() {
    echo "⬇️ Pulling latest changes..."
    git -C "$DOTFILES" pull origin main
    cmd_apply
}

# Main command router
case "${1:-}" in
    add)
        cmd_add "${2:-}"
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
    help|"")
        show_help
        ;;
    *)
        echo "❌ Unknown command: $1"
        show_help
        exit 1
        ;;
esac
