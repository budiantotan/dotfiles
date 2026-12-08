#!/usr/bin/env bash
set -euo pipefail

# Set DOTFILES env, required for all scripts
export DOTFILES="$HOME/dotfiles"
OS="$(uname -s)"

# Ask & create .env file
setup_profile() {
    local profiles=($(ls -1 "$DOTFILES/profiles" | grep -v "common"))
    local env_file="$DOTFILES/.env"

    echo "Available profiles:"
    printf '  - %s\n' "${profiles[@]}"

    read -rp "Choose profile: " profile

    for p in "${profiles[@]}"; do
        if [[ "$profile" == "$p" ]]; then
            echo "DOTFILES_PROFILE=$profile" >"$env_file"
            echo "✅ Created .env with profile: $profile"

            source "$env_file"
            return
        fi
    done

    echo "❌ Invalid profile."
    exit 1
}

echo "========================================"
echo "🚀 Dotfiles Bootstrap"
echo "========================================"
echo

setup_profile

# OS-Specific Initial Setup
if [[ "$OS" == "Darwin" ]]; then
    source "$DOTFILES/scripts/macos.sh"
    setup_xcode_select
    apply_macos_defaults
fi

# Ensure git-crypt is unlocked if we have secrets
if [[ -d "$DOTFILES/profiles/$DOTFILES_PROFILE/secrets" ]]; then
    if ! git-crypt status &>/dev/null; then
        echo "⚠️  WARNING: git-crypt is not unlocked!"
        echo "Secrets in profiles/$DOTFILES_PROFILE/secrets will not be loaded correctly."
        echo "Run 'git-crypt unlock' later to resolve this."
        echo ""
    fi
fi

# Load package manager logic
source "$DOTFILES/scripts/packages.sh"

# Install Homebrew if on Mac and missing
if [[ "$OS" == "Darwin" ]] && ! command -v brew &> /dev/null; then
    echo "⚙️ Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

echo "========================================"
echo "📦 Installing Packages & Configurations"
echo "========================================"

# 1. Process Common Packages
process_package_list "$DOTFILES/profiles/common/packages.list"

# 2. Process Profile-Specific Packages
process_package_list "$DOTFILES/profiles/$DOTFILES_PROFILE/packages.list"


echo "========================================"
echo "🎉 Bootstrap completed!"
echo "========================================"
