link_dotfiles() {
  while read -r p; do
    [ -z "$p" ] && continue
    stow --dir stow --target "$HOME" --restow "$p"
  done <"$STOW_LIST"
}

add_to_package() {
  mkdir -p "$(dirname "$target")"
  touch "$target"

  stow \
    --dir="$ROOT/stow" \
    --target="$HOME" \
    --adopt \
    --restow \
    "$package"
}
