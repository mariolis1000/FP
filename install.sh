#!/usr/bin/env sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

usage() {
  cat <<'EOF'
Usage: ./install.sh [bash|fish|both|auto]

  bash   append a guarded source line to ~/.bashrc
  fish   append a guarded source line to ~/.config/fish/config.fish
  both   do both
  auto   use $SHELL if recognized, otherwise both (default)

Safe to run more than once.
EOF
}

append_source() {
  cfg=$1
  line=$2

  mkdir -p "$(dirname "$cfg")"
  [ -f "$cfg" ] || : > "$cfg"

  if grep -Fqx "$line" "$cfg"; then
    printf 'already configured: %s\n' "$cfg"
  else
    {
      printf '\n# fp Flatpak launcher\n'
      printf '%s\n' "$line"
    } >> "$cfg"
    printf 'configured: %s\n' "$cfg"
  fi
}

target=${1:-auto}

case "$target" in
  -h|--help)
    usage
    exit 0
    ;;
  bash|fish|both)
    ;;
  auto)
    case "${SHELL-}" in
      *fish*) target=fish ;;
      *bash*) target=bash ;;
      *) target=both ;;
    esac
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

case "$target" in
  bash|both)
    append_source "$HOME/.bashrc" "source \"$repo_dir/fp.bash\""
    ;;
esac

case "$target" in
  fish|both)
    append_source "$HOME/.config/fish/config.fish" "source \"$repo_dir/fp.fish\""
    ;;
esac

printf '\nReload your shell:\n'
case "$target" in
  bash|both) printf '  source ~/.bashrc\n' ;;
esac
case "$target" in
  fish|both) printf '  source ~/.config/fish/config.fish\n' ;;
esac
