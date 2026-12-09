#!/usr/bin/env bash
# Boot-time services are deliberately off; start-services.service brings the
# non-essential ones up after login (see root/etc/systemd/system/).
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Service policy"

for svc in NetworkManager.service avahi-daemon.service bluetooth.service \
           upower.service vnstat.service sshd.service cups.service \
           nmb.service smb.service libvirtd.service waydroid-container.service; do
  if systemctl is-enabled --quiet "$svc" 2>/dev/null; then
    sudo systemctl disable "$svc" >/dev/null
    ok "disabled $svc"
  else
    skip "$svc"
  fi
done

for svc in systemd-timesyncd switch-to-tty1-shutdown.service start-services.service; do
  sudo systemctl enable --now "$svc"
  ok "$svc enabled"
done

if systemctl cat paccache.timer >/dev/null 2>&1; then
  sudo systemctl enable --now paccache.timer
  ok "paccache.timer enabled (pacman cache stays bounded)"
else
  skip "paccache.timer (pacman-contrib missing)"
fi
