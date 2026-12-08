install_homebrew() {
    if ! which brew >/dev/null; then
        echo "⚙️ Installing Homebrew..."

        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

        echo "✅ Homebrew installed."
        return
    fi

    echo "✅ Homebrew already installed. Skipping."
}

install_brew_packages() {
    local brewfile = "$DOTFILES/macos/Brewfile"

    echo "⚙️ Installing missing brew packages..."
    brew bundle --file "$brewfile" --no-upgrade

    echo "✅ Brew packages installed."
}

brew_dump() {
    local brewfile = "$DOTFILES/macos/Brewfile"

    brew bundle dump --force --brews --casks --taps --mas --no-describe --file "$BREWFILE"

    echo "✅ Brew dumped successfully, check $BREWFILE"
}

brew_override() {
    local brewfile = "$DOTFILES/macos/Brewfile"
    local commands=('install' 'uninstall')
    local main_command="${1}"

    brew ${@}

    for command in "${commands[@]}"; do
        [[ "${command}" == "${main_command}" ]] && brew_dump
    done
}
