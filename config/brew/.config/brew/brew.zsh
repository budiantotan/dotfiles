# =============================================================================
# brew wrapper: keep Brewfiles in sync on install/uninstall/tap/untap.
# Targets: profiles/common, profiles/<profile>, or Brewfile.local (this machine
# only, gitignored: for internal/work tools that must not reach the public repo).
# Interactive shells only. Bypass with `command brew …` or `BREW_NO_TRACK=1 brew …`.
# =============================================================================
brew() {
    command brew "$@" || return $?

    [[ -o interactive && -z $BREW_NO_TRACK && -f $DOTFILES/.env ]] || return 0

    local sub=$1
    shift
    local profile=${${(M)${(f)"$(<$DOTFILES/.env)"}:#DOTFILES_PROFILE=*}#DOTFILES_PROFILE=}
    profile=${profile//[\"\' ]/}
    [[ -n $profile && -d $DOTFILES/profiles/$profile ]] || return 0

    local common=$DOTFILES/profiles/common/Brewfile
    local own=$DOTFILES/profiles/$profile/Brewfile
    local localf=$DOTFILES/Brewfile.local
    local -a pkgs=(${@:#-*}) type=()

    case $sub in
        install)
            (( ${@[(I)--cask]} || ${@[(I)--casks]} )) && type=(--cask)
            ;;
        tap)
            type=(--tap)
            pkgs=($pkgs[1])   # second positional arg of `brew tap` is a URL
            ;;
        untap) type=(--tap) ;;
        uninstall|remove|rm) ;;
        *) return 0 ;;
    esac
    (( $#pkgs )) || return 0

    case $sub in
        install|tap)
            local -a new=() p
            for p in $pkgs; do
                command grep -qE "^(brew|cask|tap) \"([^\"]*/)?${p}\"" $common $own $localf 2>/dev/null || new+=($p)
            done
            (( $#new )) || return 0

            local ans
            read -k1 "ans?Track ${(j:, :)new} in [c]ommon / [p]rofile ($profile) / [l]ocal (not in git) / [s]kip? "
            print
            case $ans in
                [cC]) command brew bundle add --file=$common $type $new && print "✓ added to profiles/common/Brewfile" ;;
                [pP]) command brew bundle add --file=$own $type $new && print "✓ added to profiles/$profile/Brewfile" ;;
                [lL]) command brew bundle add --file=$localf $type $new && print "✓ added to Brewfile.local (this machine, not in git)" ;;
                *)    print "⏭  not tracked" ;;
            esac
            ;;
        *)
            local f
            for f in $common $own $localf; do
                command grep -qE "^(brew|cask|tap) \"([^\"]*/)?(${(j:|:)pkgs})\"" $f 2>/dev/null || continue
                command brew bundle remove --file=$f $type $pkgs >/dev/null && print "✓ removed from ${f#$DOTFILES/}"
            done
            ;;
    esac
    return 0
}
