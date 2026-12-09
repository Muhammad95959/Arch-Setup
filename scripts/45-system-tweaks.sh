#!/usr/bin/env bash
# systemd stop timeout, UPower critical action, locale.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Systemd + UPower tweaks"

# 3 s was too aggressive for btrfs/wayland shutdowns; 10 s is still snappy.
sudo sed -Ei 's/^#?DefaultTimeoutStopSec=.*/DefaultTimeoutStopSec=10s/' /etc/systemd/system.conf
ok "DefaultTimeoutStopSec → 10s"

if grep -q '^CriticalPowerAction=' /etc/UPower/UPower.conf 2>/dev/null; then
  sudo sed -Ei 's/^CriticalPowerAction=.*/CriticalPowerAction=PowerOff/' /etc/UPower/UPower.conf
else
  echo 'CriticalPowerAction=PowerOff' | sudo tee -a /etc/UPower/UPower.conf >/dev/null
fi
ok "UPower CriticalPowerAction → PowerOff"

log "Locale"
if ! grep -Eq '^#?en_US\.UTF-8 UTF-8' /etc/locale.gen; then
  warn "/etc/locale.gen has no en_US.UTF-8 line — add it and run locale-gen"
fi
if ! grep -Eq '^en_US\.UTF-8 UTF-8' /etc/locale.gen; then
  sudo sed -Ei 's/^#?(en_US\.UTF-8 UTF-8)/\1/' /etc/locale.gen
fi
sudo locale-gen >/dev/null
ok "locale en_US.UTF-8 generated"
