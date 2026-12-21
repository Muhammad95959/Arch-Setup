#!/usr/bin/env bash
# Copy the repo's root/ overlay onto /, then render machine-specific boot data.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Copying root/ overlay"
run sudo cp -rf --preserve=mode,timestamps "$ROOT_DIR/." /
sudo chmod 755 /usr/local/bin/auto-ytdlp \
               /usr/local/bin/bilal \
               /usr/local/bin/confet \
               /usr/local/bin/hyprland-minimizer \
               /usr/local/bin/hyprland-silent \
               /usr/local/bin/snapper-systemd-boot.sh
ok "root files copied"

log "Rendering boot entries"
ROOT_UUID="$(findmnt -no UUID / || true)"
entry=/boot/loader/entries/arch.conf
if [[ ! -e "$entry" ]]; then
  warn "missing $entry — run bootctl install"
elif [[ -n "$ROOT_UUID" ]]; then
  sudo sed -Ei \
    -e "s/@ROOT_UUID@/$ROOT_UUID/g" \
    -e "s/root=UUID=[^ ]+/root=UUID=$ROOT_UUID/" \
    "$entry"
  ok "boot entry → root UUID $ROOT_UUID"
else
  warn "could not detect root UUID — edit $entry by hand"
fi

if command -v booster >/dev/null; then
  log "Building booster initramfs"
  kver="$(basename "$(find /usr/lib/modules -maxdepth 1 -type d -name '[0-9]*' | sort -V | tail -n1)")"
  if [[ -n "$kver" ]]; then
    sudo booster build --force --kernel-version "$kver" /boot/booster-linux.img \
      || warn "booster build failed — fix before rebooting"
  else
    warn "no kernel in /usr/lib/modules — skipping booster"
  fi
fi

sudo bootctl update --graceful 2>/dev/null || true
ok "bootloader refreshed"
