#!/usr/bin/env bash
# /etc/pacman.conf tweaks: colors and more parallel downloads.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Pacman configuration"

if grep -qx 'Color' /etc/pacman.conf; then
  skip "Color"
else
  sudo sed -Ei 's/^#Color$/Color/' /etc/pacman.conf
  ok "Color enabled"
fi

if grep -q '^ParallelDownloads = 10' /etc/pacman.conf; then
  skip "ParallelDownloads"
else
  sudo sed -Ei 's/^#?ParallelDownloads = [0-9]+/ParallelDownloads = 10/' /etc/pacman.conf
  grep -q '^ParallelDownloads = 10' /etc/pacman.conf \
    && ok "ParallelDownloads → 10" \
    || warn "could not find 'ParallelDownloads' in /etc/pacman.conf — set it by hand"
fi
