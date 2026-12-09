#!/usr/bin/env bash
# Global npm packages, installed under ~/.local/share/npm.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Global npm packages"

command -v npm >/dev/null || die "npm missing (should come from native-packages.txt)"

mkdir -p "$TARGET_HOME/.local/share/npm"
npm config set prefix "$TARGET_HOME/.local/share/npm"

mapfile -t pkgs < <(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/npm-packages.txt")
((${#pkgs[@]})) || die "npm-packages.txt is empty"

if (( DRY_RUN )); then
  printf '    \033[2m[dry-run] npm install -g %s\033[0m\n' "${pkgs[*]}"
else
  npm install -g --allow-scripts=@opencode/cli "${pkgs[@]}"
fi
ok "${#pkgs[@]} npm packages"
ok "ensure $TARGET_HOME/.local/share/npm/bin is on PATH (DotFiles zshrc does this)"
