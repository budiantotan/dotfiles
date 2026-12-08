#!/usr/bin/env bash
# install.sh — set up a new Mac from these dotfiles.
#
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/budiantotan/dotfiles/main/install.sh)"
#
# Safe to re-run: every step checks first and skips work that is already done,
# so after a failure, fix the cause and run it again. It must stay standalone
# (it runs before the repo exists) and compatible with macOS /bin/bash 3.2.
set -uo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles}"
REPO_URL="${DOTFILES_REPO:-https://github.com/budiantotan/dotfiles.git}"

if [[ "$(uname -m)" == "arm64" ]]; then
    BREW_BIN=/opt/homebrew/bin/brew
else
    BREW_BIN=/usr/local/bin/brew
fi

PROFILE=""
YES=0
DRY_RUN=0
SKIP_DEFAULTS=0
SUDO_KEEPALIVE_PID=""

# -----------------------------------------------------------------------------
# Output and prompts
# -----------------------------------------------------------------------------
if [[ -t 1 ]]; then
    C_RED=$'\033[31m' C_GRN=$'\033[32m' C_YLW=$'\033[33m' C_BLU=$'\033[34m' C_DIM=$'\033[2m' C_BLD=$'\033[1m' C_RST=$'\033[0m'
else
    C_RED='' C_GRN='' C_YLW='' C_BLU='' C_DIM='' C_BLD='' C_RST=''
fi
info() { printf '%s==>%s %s\n' "$C_BLU" "$C_RST" "$*"; }
ok()   { printf '%s✓%s %s\n' "$C_GRN" "$C_RST" "$*"; }
warn() { printf '%s!%s %s\n' "$C_YLW" "$C_RST" "$*" >&2; }
die()  { printf '%s✗%s %s\n' "$C_RED" "$C_RST" "$*" >&2; exit 1; }
dim()  { printf '%s%s%s\n' "$C_DIM" "$*" "$C_RST"; }

# Run a command, or only print it with --dry-run.
run() {
    if (( DRY_RUN )); then
        dim "[dry-run] $*"
    else
        "$@"
    fi
}

# Prompt on the terminal even when stdin is a pipe. $1 = prompt, $2 = default.
ask() {
    local reply=""
    if (( ! YES )) && (exec </dev/tty) 2>/dev/null; then
        read -r -p "$1" reply </dev/tty || reply=""
    fi
    printf '%s' "${reply:-$2}"
}

confirm_yes() { # default yes
    (( YES )) && return 0
    local reply
    reply="$(ask "$1 [Y/n] " "y")"
    [[ "$reply" != [nN]* ]]
}

usage() {
    cat <<'EOF'
install.sh — set up a new Mac from these dotfiles

Usage: install.sh [options]

Options:
  --profile <name>   Machine profile (a folder in profiles/, e.g. work, personal)
  --yes              Non-interactive: no prompts; skips steps that need input
                     (git identity, SSH/GitHub login). Requires --profile on first run.
  --skip-defaults    Don't apply macOS defaults (macos/set_defaults.sh)
  --dry-run          Show what would happen without changing anything
  -h, --help         Show this help

Environment:
  DOTFILES       Where to clone the repo (default: ~/dotfiles)
  DOTFILES_REPO  Clone URL (default: https://github.com/budiantotan/dotfiles.git)
EOF
}

# -----------------------------------------------------------------------------
# Step runner: each step sets STEP_STATUS (ok|skipped) and STEP_NOTE, and
# returns non-zero on failure. Required steps stop the script when they fail.
# -----------------------------------------------------------------------------
RESULTS=()

step() { # $1 required|optional, $2 title, $3 function
    local need="$1" title="$2" fn="$3"
    printf '\n%s━━ %s%s\n' "$C_BLD" "$title" "$C_RST"
    STEP_STATUS="ok"
    STEP_NOTE=""
    if "$fn"; then
        RESULTS+=("${STEP_STATUS}|${title}|${STEP_NOTE}")
        [[ "$STEP_STATUS" == "skipped" ]] && dim "skipped: ${STEP_NOTE}"
    else
        RESULTS+=("failed|${title}|${STEP_NOTE}")
        warn "${title} failed${STEP_NOTE:+: ${STEP_NOTE}}"
        if [[ "$need" == "required" ]]; then
            summary
            die "Fix the error above and re-run install.sh; finished steps will be skipped."
        fi
    fi
}

skip() { STEP_STATUS="skipped"; STEP_NOTE="$1"; }

# -----------------------------------------------------------------------------
# Steps
# -----------------------------------------------------------------------------
step_preflight() {
    [[ "$(uname -s)" == "Darwin" ]] || { STEP_NOTE="macOS only"; return 1; }
    [[ "$EUID" -ne 0 ]] || { STEP_NOTE="run as your user, not root (it asks for sudo itself)"; return 1; }
    info "macOS $(sw_vers -productVersion) on $(uname -m); dotfiles in ${DOTFILES/#$HOME/~}"
    (( DRY_RUN )) && return 0

    info "Asking for your password once (Homebrew, Rosetta and macOS defaults need sudo)"
    sudo -v || { STEP_NOTE="sudo is required"; return 1; }
    # Keep sudo alive until this script exits
    while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
    SUDO_KEEPALIVE_PID=$!
}

step_clt() {
    if xcode-select -p >/dev/null 2>&1; then
        skip "already installed"
        return 0
    fi
    info "Installing Xcode Command Line Tools (this takes a few minutes)"
    if (( DRY_RUN )); then
        dim "[dry-run] sudo softwareupdate --install 'Command Line Tools for Xcode-…'"
        return 0
    fi

    # Headless install: this marker makes softwareupdate list the CLT package
    local marker=/tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress label
    touch "$marker"
    label="$(softwareupdate --list 2>/dev/null |
        sed -n 's/^[*[:space:]]*Label: \(Command Line Tools.*\)$/\1/p' | sort -V | tail -n1)"
    if [[ -n "$label" ]]; then
        sudo softwareupdate --install "$label" --verbose
    fi
    rm -f "$marker"

    if ! xcode-select -p >/dev/null 2>&1; then
        warn "Headless install didn't work; opening Apple's installer instead"
        xcode-select --install 2>/dev/null || true
        info "Waiting for the Command Line Tools installer to finish…"
        until xcode-select -p >/dev/null 2>&1; do sleep 10; done
    fi
    ok "Command Line Tools installed"
}

step_rosetta() {
    if [[ "$(uname -m)" != "arm64" ]]; then
        skip "not needed on Intel"
        return 0
    fi
    if /usr/bin/pgrep -q oahd || [[ -f /Library/Apple/usr/share/rosetta/rosetta ]]; then
        skip "already installed"
        return 0
    fi
    run sudo softwareupdate --install-rosetta --agree-to-license
}

step_homebrew() {
    if [[ -x "$BREW_BIN" ]]; then
        skip "already installed"
    else
        info "Installing Homebrew"
        if (( DRY_RUN )); then
            # shellcheck disable=SC2016  # printed literally, not expanded
            dim '[dry-run] NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
        else
            NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" ||
                return 1
        fi
    fi
    # Put brew (and everything it installs) on PATH for the rest of this script
    if [[ -x "$BREW_BIN" ]]; then
        eval "$("$BREW_BIN" shellenv)"
    fi
    export HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_ENV_HINTS=1
}

step_repo() {
    if [[ -d "$DOTFILES/.git" ]]; then
        if [[ -n "$(git -C "$DOTFILES" status --porcelain 2>/dev/null)" ]]; then
            skip "already cloned; local changes present, so not pulling"
            return 0
        fi
        if run git -C "$DOTFILES" pull --ff-only; then
            STEP_NOTE="updated with git pull"
        else
            skip "already cloned; git pull failed (offline or diverged), using the local copy"
        fi
        return 0
    fi
    if [[ -e "$DOTFILES" ]]; then
        STEP_NOTE="${DOTFILES/#$HOME/~} exists but is not a git repository"
        return 1
    fi
    # HTTPS: no SSH key or GitHub login exists yet (the SSH step switches it later)
    run git clone "$REPO_URL" "$DOTFILES"
}

step_profile() {
    local env_file="$DOTFILES/.env" current="" p choice i
    local -a profiles=()

    for p in "$DOTFILES"/profiles/*/; do
        [[ -d "$p" ]] || continue
        p="$(basename "$p")"
        [[ "$p" == "common" ]] || profiles+=("$p")
    done
    if (( ${#profiles[@]} == 0 )); then
        if (( DRY_RUN )); then
            skip "repo not cloned yet (dry run)"
            return 0
        fi
        STEP_NOTE="no profiles found in ${DOTFILES/#$HOME/~}/profiles"
        return 1
    fi

    current="$(sed -n 's/^DOTFILES_PROFILE=//p' "$env_file" 2>/dev/null | tail -n1)"

    if [[ -z "$PROFILE" && -n "$current" ]]; then
        skip "already set to '$current' in .env"
        PROFILE="$current"
        return 0
    fi

    if [[ -z "$PROFILE" ]]; then
        if (( YES )); then
            STEP_NOTE="pass --profile <$(IFS='|'; echo "${profiles[*]}")> with --yes"
            return 1
        fi
        info "Which profile is this machine?"
        i=1
        for p in "${profiles[@]}"; do
            printf '  %d) %s\n' "$i" "$p"
            i=$((i + 1))
        done
        choice="$(ask "Profile [1-${#profiles[@]}]: " "")"
        if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#profiles[@]} )); then
            PROFILE="${profiles[$((choice - 1))]}"
        else
            PROFILE="$choice"
        fi
    fi

    for p in "${profiles[@]}"; do
        if [[ "$p" == "$PROFILE" ]]; then
            run sh -c 'printf "DOTFILES_PROFILE=%s\n" "$1" > "$2"' _ "$PROFILE" "$env_file"
            STEP_NOTE="$PROFILE"
            return 0
        fi
    done
    STEP_NOTE="unknown profile '$PROFILE' (choose from: ${profiles[*]})"
    return 1
}

step_apply() {
    local dot="$DOTFILES/config/bin/.local/bin/dot"
    if (( DRY_RUN )) && [[ ! -f "$DOTFILES/.env" ]]; then
        skip "no profile chosen yet (dry run)"
        return 0
    fi
    [[ -x "$dot" ]] || { STEP_NOTE="dot not found at ${dot/#$HOME/~}"; return 1; }

    # dot links configs with stow, so it must exist before the first apply
    if ! command -v stow >/dev/null; then
        run brew install stow || { STEP_NOTE="could not install stow"; return 1; }
    fi

    info "dot apply: Brewfile packages, config links, git setup, mise runtimes"
    if (( DRY_RUN )); then
        "$dot" apply --dry-run
    else
        "$dot" apply
    fi
}

step_git_identity() {
    local name email
    name="$(git config --global user.name 2>/dev/null || true)"
    email="$(git config --global user.email 2>/dev/null || true)"
    if [[ -n "$name" && -n "$email" ]]; then
        skip "already set ($name)"
        return 0
    fi
    if (( YES )); then
        skip "needs input; run: git config --global user.name '…' && git config --global user.email '…'"
        return 0
    fi
    info "Git identity (saved in ~/.gitconfig, which stays on this machine)"
    [[ -n "$name" ]] || name="$(ask "  user.name: " "")"
    [[ -n "$email" ]] || email="$(ask "  user.email (a GitHub noreply address works): " "")"
    if [[ -z "$name" || -z "$email" ]]; then
        skip "left empty; set it later with git config --global"
        return 0
    fi
    run git config --global user.name "$name" && run git config --global user.email "$email"
}

step_github() {
    local key="$HOME/.ssh/id_ed25519" pub keys origin ssh_url

    if (( YES )); then
        skip "needs a browser login; re-run install.sh without --yes"
        return 0
    fi

    # 1. SSH key, unlocked through the macOS Keychain
    if [[ ! -f "$key" ]]; then
        info "Creating an SSH key. Choose a passphrase; the macOS Keychain remembers it."
        run mkdir -p "$HOME/.ssh"
        run chmod 700 "$HOME/.ssh"
        run ssh-keygen -t ed25519 -f "$key" -C "$USER@$(scutil --get LocalHostName 2>/dev/null || hostname -s)" ||
            { STEP_NOTE="ssh-keygen failed"; return 1; }
    fi
    if ! grep -qs 'UseKeychain' "$HOME/.ssh/config"; then
        run sh -c 'printf "%s\n" "Host github.com" "    AddKeysToAgent yes" "    UseKeychain yes" "    IdentityFile ~/.ssh/id_ed25519" "" >> "$1"' _ "$HOME/.ssh/config"
        run chmod 600 "$HOME/.ssh/config"
    fi
    run ssh-add --apple-use-keychain "$key" 2>/dev/null || true

    # 2. GitHub CLI login (browser) with permission to manage SSH keys
    if ! gh auth status --hostname github.com >/dev/null 2>&1; then
        run gh auth login --hostname github.com --git-protocol ssh --web --skip-ssh-key --scopes admin:public_key ||
            { STEP_NOTE="gh auth login failed"; return 1; }
    fi
    if (( DRY_RUN )) && [[ ! -f "$key.pub" ]]; then
        STEP_NOTE="would upload the new key and switch the remote to SSH"
        return 0
    fi

    # 3. Upload the public key unless GitHub already has it
    pub="$(awk '{ print $1" "$2 }' "$key.pub")"
    if ! keys="$(gh api user/keys --jq '.[].key' 2>/dev/null)"; then
        run gh auth refresh --hostname github.com --scopes admin:public_key
        keys="$(gh api user/keys --jq '.[].key' 2>/dev/null || true)"
    fi
    if printf '%s\n' "$keys" | grep -qxF "$pub"; then
        ok "SSH key already on GitHub"
    else
        run gh ssh-key add "$key.pub" --title "$(scutil --get ComputerName 2>/dev/null || hostname -s)" ||
            { STEP_NOTE="could not upload the SSH key"; return 1; }
    fi

    # 4. Switch this repo from HTTPS to SSH and test the connection
    origin="$(git -C "$DOTFILES" remote get-url origin 2>/dev/null || true)"
    if [[ "$origin" == https://github.com/* ]]; then
        ssh_url="git@github.com:${origin#https://github.com/}"
        run git -C "$DOTFILES" remote set-url origin "$ssh_url"
    fi
    if (( ! DRY_RUN )); then
        if ssh -T -o StrictHostKeyChecking=accept-new git@github.com 2>&1 | grep -q 'successfully authenticated'; then
            ok "SSH to GitHub works"
        else
            STEP_NOTE="ssh -T git@github.com did not authenticate"
            return 1
        fi
    fi
}

step_secrets() {
    skip "private secrets repo not set up yet (see docs/plan.md)"
}

step_macos_defaults() {
    local script="$DOTFILES/macos/set_defaults.sh"
    if (( SKIP_DEFAULTS )); then
        skip "--skip-defaults"
        return 0
    fi
    [[ -f "$script" ]] || { STEP_NOTE="${script/#$HOME/~} not found"; return 1; }
    if ! confirm_yes "Apply macOS defaults now? (restarts Dock and Finder; some need a log out)"; then
        skip "declined; run later: bash ${script/#$HOME/~}"
        return 0
    fi
    run bash "$script"
}

# -----------------------------------------------------------------------------
# Summary
# -----------------------------------------------------------------------------
summary() {
    local r status title note icon
    printf '\n%s━━ Summary%s\n' "$C_BLD" "$C_RST"
    for r in "${RESULTS[@]+"${RESULTS[@]}"}"; do
        status="${r%%|*}"; r="${r#*|}"
        title="${r%%|*}"; note="${r#*|}"
        case "$status" in
            ok)      icon="${C_GRN}✓${C_RST}" ;;
            skipped) icon="${C_DIM}–${C_RST}" ;;
            *)       icon="${C_RED}✗${C_RST}" ;;
        esac
        printf '  %s %-28s %s%s%s\n' "$icon" "$title" "$C_DIM" "$note" "$C_RST"
    done
}

checklist() {
    cat <<EOF

${C_BLD}Manual steps${C_RST}
  1. Log out and back in (key repeat, Spaces, menu bar settings)
  2. Open Karabiner-Elements and OmniWM; grant Accessibility and Input Monitoring
  3. Optional: brew services start sketchybar && brew services start borders
  4. VS Code: keep Settings Sync off (settings and extensions come from this repo)
  5. Restore ~/dotfiles/Brewfile.local (machine-only packages, not in git) if you keep one, then: dot apply
  6. Open a new terminal (or run: exec zsh)
EOF
}

cleanup() {
    if [[ -n "$SUDO_KEEPALIVE_PID" ]]; then
        kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true
    fi
}

# -----------------------------------------------------------------------------
# Main
# -----------------------------------------------------------------------------
main() {
    while (( $# )); do
        case "$1" in
            --profile)       [[ -n "${2:-}" ]] || die "--profile needs a name"; PROFILE="$2"; shift 2 ;;
            --profile=*)     PROFILE="${1#--profile=}"; shift ;;
            --yes|-y)        YES=1; shift ;;
            --skip-defaults) SKIP_DEFAULTS=1; shift ;;
            --dry-run)       DRY_RUN=1; shift ;;
            -h|--help)       usage; exit 0 ;;
            *)               usage >&2; die "Unknown option: $1" ;;
        esac
    done
    trap cleanup EXIT

    printf '%sDotfiles setup%s%s\n' "$C_BLD" "$C_RST" "$( (( DRY_RUN )) && printf ' (dry run: nothing will change)')"

    step required "Preflight"                  step_preflight
    step required "Xcode Command Line Tools"   step_clt
    step optional "Rosetta 2"                  step_rosetta
    step required "Homebrew"                   step_homebrew
    step required "Clone dotfiles"             step_repo
    step required "Profile"                    step_profile
    step required "Packages and config links"  step_apply
    step optional "Git identity"               step_git_identity
    step optional "SSH key and GitHub"         step_github
    step optional "Secrets"                    step_secrets
    step optional "macOS defaults"             step_macos_defaults

    summary
    checklist
}

# Run only when executed (also via bash -c "$(curl …)"), not when sourced for tests
if [[ "${BASH_SOURCE[0]:-$0}" == "$0" ]]; then
    main "$@"
fi
