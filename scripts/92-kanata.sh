#!/usr/bin/env bash
# kanata runs as a system service and reads /root/.config/kanata, which only
# exists after 90-root-symlinks.sh — so it must be started last, not in 65.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "kanata keyboard remapper"

# /root is mode 0750, so the unprivileged user cannot stat the config itself.
if ! sudo test -f /root/.config/kanata/kanata.kbd; then
  warn "/root/.config/kanata/kanata.kbd missing — run ./post-install.sh --only 90 first"
  exit 0
fi

if systemctl is-active --quiet kanata.service; then
  skip "kanata.service already running"
else
  sudo systemctl enable --now kanata.service
  ok "kanata.service enabled and started"
fi
