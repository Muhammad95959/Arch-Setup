#!/usr/bin/env bash
# Full system upgrade before anything is installed.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "System update"

run sudo pacman -Syu --noconfirm
ok "system up to date"
