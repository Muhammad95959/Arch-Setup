# Shared helpers for the post-install modules. This file is sourced, never executed.
# shellcheck shell=bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT_DIR="$REPO_ROOT/root"

# The human user the machine is being set up for. Works both for
# `./post-install.sh` and `sudo -u muhammad ./post-install.sh`.
TARGET_USER="${SUDO_USER:-$(id -un)}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
DRY_RUN="${DRY_RUN:-0}"

log()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()   { printf '    \033[32m✓\033[0m %s\n' "$*"; }
skip() { printf '    \033[2m→ %s (already done, skipping)\033[0m\n' "$*"; }
warn() { printf '    \033[1;33m!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

# run CMD... — executes, or prints the command when DRY_RUN=1.
run() {
  if (( DRY_RUN )); then
    printf '    \033[2m[dry-run] %s\033[0m\n' "$*"
  else
    "$@"
  fi
}

# pkg_install FILE — install every package listed in FILE with paru.
# Arguments are passed as an array: paru does not read targets from stdin.
pkg_install() {
  local file="$1"
  local -a pkgs=()

  [[ -f "$file" ]] || die "package list not found: $file"
  mapfile -t pkgs < <(grep -vE '^[[:space:]]*(#|$)' "$file")
  ((${#pkgs[@]})) || die "package list is empty: $file"

  log "Installing ${#pkgs[@]} packages from $(basename "$file")"
  if (( DRY_RUN )); then
    printf '    \033[2m[dry-run] paru -S --needed --noconfirm %s\033[0m\n' "${pkgs[*]}"
    return 0
  fi

  paru -S --needed --noconfirm "${pkgs[@]}"
  ok "$(basename "$file")"
}

user_in_group() { id -nG "$TARGET_USER" 2>/dev/null | grep -qw "$1"; }
