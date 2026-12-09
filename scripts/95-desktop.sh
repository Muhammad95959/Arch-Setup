#!/usr/bin/env bash
# GTK theme prefs and Flatpak access to the theme directory.
# Runs after DotFiles: the Tokyonight theme comes from there.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "GTK dark mode"

if [[ ! -d "$TARGET_HOME/.local/share/themes/Tokyonight-Dark" ]]; then
  warn "Tokyonight-Dark theme missing — stow DotFiles first (module 85)"
fi

if gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null &&
   gsettings set org.gnome.desktop.interface gtk-theme Tokyonight-Dark 2>/dev/null; then
  ok "color-scheme=prefer-dark, gtk-theme=Tokyonight-Dark"
else
  warn "gsettings failed (no D-Bus session?) — run this inside the graphical session"
fi

sudo flatpak override --filesystem="$TARGET_HOME/.local/share/themes"
ok "flatpak apps can read $TARGET_HOME/.local/share/themes"
