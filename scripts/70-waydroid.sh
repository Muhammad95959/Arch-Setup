#!/usr/bin/env bash
# Waydroid initialisation. Needs network, so it runs after NetworkManager is up.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Waydroid"

LOCAL_IMAGES="/mnt/Disk_D/Muhammad/Waydroid-Images"
if [[ -f "$LOCAL_IMAGES/system.img" && -f "$LOCAL_IMAGES/vendor.img" ]]; then
  sudo mkdir -p /etc/waydroid-extra/images
  sudo cp -f "$LOCAL_IMAGES"/*.img /etc/waydroid-extra/images/
  ok "local images staged in /etc/waydroid-extra/images"
else
  skip "no local images at $LOCAL_IMAGES"
fi

# NetworkManager is disabled at boot; make sure it is up before downloading.
sudo systemctl start NetworkManager 2>/dev/null || true

if [[ -f /var/lib/waydroid/waydroid.cfg ]]; then
  skip "waydroid already initialised"
else
  log "waydroid init (GAPPS, downloads ~1-2 GB)"
  if sudo waydroid init -s GAPPS; then
    ok "waydroid initialised"
  else
    warn "waydroid init failed — run 'sudo waydroid init -s GAPPS' manually"
  fi
fi

# Waydroid needs the binder module; load it now so the first start works.
sudo modprobe binder_linux 2>/dev/null || warn "binder_linux not loadable — waydroid will fail to start"
