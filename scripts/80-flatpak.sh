#!/usr/bin/env bash
# Flatpak apps. The flathub remote is added explicitly so a fresh system works.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Flatpak apps"

command -v flatpak >/dev/null || die "flatpak missing (should come from native-packages.txt)"

run sudo flatpak remote-add --if-not-exists flathub \
  https://dl.flathub.org/repo/flathub.flatpakrepo

run flatpak install -y --noninteractive flathub \
  io.github._0xzer0x.qurancompanion \
  net.sapples.LiveCaptions
ok "flatpak apps installed"
