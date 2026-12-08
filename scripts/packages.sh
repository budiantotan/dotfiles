#!/usr/bin/env bash

# OS Detection
OS="$(uname -s)"

install_package() {
    local tool=$1

    # 1. OS-Aware Installation
    if [[ "$OS" == "Darwin" ]]; then
        # macOS: Use Homebrew
        if ! brew list "$tool" &>/dev/null && ! brew list --cask "$tool" &>/dev/null; then
            echo "🍺 Installing $tool via Homebrew..."
            # Try as formula first, then cask if it fails
            brew install "$tool" 2>/dev/null || brew install --cask "$tool"
        else
            echo "✅ $tool is already installed."
        fi
    elif [[ "$OS" == "Linux" ]]; then
        # Linux: Detect and use native package manager
        if command -v apt-get &> /dev/null; then
            if ! dpkg -s "$tool" &>/dev/null; then
                echo "📦 Installing $tool via apt..."
                sudo apt-get install -y "$tool"
            else
                echo "✅ $tool is already installed."
            fi
        elif command -v dnf &> /dev/null; then
            if ! dnf list installed "$tool" &>/dev/null; then
                echo "📦 Installing $tool via dnf..."
                sudo dnf install -y "$tool"
            else
                echo "✅ $tool is already installed."
            fi
        else
            echo "⚠️  No supported package manager found on Linux for $tool"
        fi
    fi

    # 2. Apply Stow Configuration
    # Check if a directory with this tool's name exists in the stow/ folder
    if [[ -d "$DOTFILES/stow/$tool" ]]; then
        echo "🔗 Stowing configuration for $tool..."
        stow -d "$DOTFILES/stow" -t "$HOME" "$tool"
    fi
}

process_package_list() {
    local list_file=$1
    if [[ -f "$list_file" ]]; then
        echo "📄 Processing $list_file..."
        while IFS= read -r pkg || [[ -n "$pkg" ]]; do
            # Ignore comments and empty lines
            [[ "$pkg" =~ ^#.*$ ]] || [[ -z "$pkg" ]] && continue
            
            # Trim whitespace
            pkg=$(echo "$pkg" | xargs)
            
            install_package "$pkg"
        done < "$list_file"
    fi
}
