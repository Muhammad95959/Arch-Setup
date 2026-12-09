#!/usr/bin/env bash
# libvirt and flutter group membership.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Virtualization setup"

if user_in_group libvirt; then
  skip "$TARGET_USER already in libvirt group"
else
  sudo usermod -aG libvirt "$TARGET_USER"
  ok "$TARGET_USER added to libvirt (re-login required)"
fi

# flutter-bin (AUR) creates the flutter group; only add the user when it exists.
if getent group flutter >/dev/null; then
  if user_in_group flutter; then
    skip "$TARGET_USER already in flutter group"
  else
    sudo usermod -aG flutter "$TARGET_USER"
    ok "$TARGET_USER added to flutter"
  fi
else
  skip "flutter group does not exist"
fi
