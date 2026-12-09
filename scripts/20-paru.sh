#!/usr/bin/env bash
# Build the AUR helper from source when it is not present yet.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "AUR helper (paru)"

if command -v paru >/dev/null; then
  skip "paru"
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

git clone --depth 1 https://aur.archlinux.org/paru.git "$tmp/paru"
( cd "$tmp/paru" && makepkg -si --noconfirm )
ok "paru installed"
