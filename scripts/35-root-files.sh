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

# The mkinitcpio entry is only useful when an initramfs image exists for it.
if [[ -f /boot/loader/entries/arch-fallback.conf ]]; then
  if command -v mkinitcpio >/dev/null; then
    if [[ ! -f /boot/initramfs-linux.img ]]; then
      log "Generating mkinitcpio fallback image"
      sudo mkinitcpio -P || warn "mkinitcpio failed — fallback entry may not boot"
    fi
  else
    warn "mkinitcpio not installed — removing arch-fallback.conf (booster-only boot)"
    sudo rm -f /boot/loader/entries/arch-fallback.conf
  fi
fi

log "Rendering boot entries"
ROOT_UUID="$(findmnt -no UUID / || true)"
if [[ -n "$ROOT_UUID" ]]; then
  for entry in /boot/loader/entries/arch*.conf; do
    [[ -e "$entry" ]] || continue
    sudo sed -Ei \
      -e "s/@ROOT_UUID@/$ROOT_UUID/g" \
      -e "s/root=UUID=[^ ]+/root=UUID=$ROOT_UUID/" \
      "$entry"
  done
  ok "boot entries → root UUID $ROOT_UUID"
else
  warn "could not detect root UUID — edit /boot/loader/entries/arch*.conf by hand"
fi

if command -v booster >/dev/null; then
  log "Building booster initramfs"
  kver="$(basename "$(find /usr/lib/modules -maxdepth 1 -type d -name '[0-9]*' | sort -V | tail -n1)")"
  if [[ -n "$kver" ]]; then
    if ! sudo booster build --force --kernel-version "$kver" /boot/booster-linux.img; then
      warn "booster build failed"
      if command -v mkinitcpio >/dev/null; then
        sudo mkinitcpio -P
      else
        warn "mkinitcpio not installed — no fallback initramfs; fix booster before rebooting"
      fi
    fi
  else
    warn "no kernel in /usr/lib/modules — skipping booster"
  fi
fi

sudo bootctl update --graceful 2>/dev/null || true
ok "bootloader refreshed"
