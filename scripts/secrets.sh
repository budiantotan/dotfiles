unlock_secrets() {
  command -v git-crypt >/dev/null && git-crypt unlock || true
}
