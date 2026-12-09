#!/usr/bin/env bash
# Snapper cleanup timer + bootable snapshot entries in systemd-boot.
# pacman pre/post snapshots come from snap-pac (installed with the packages).
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Snapper + systemd-boot"

if ! findmnt -no FSTYPE / | grep -qx btrfs; then
  warn "root is not btrfs — skipping"
  exit 0
fi

if [[ ! -e /.snapshots ]]; then
  warn "/.snapshots is missing — create the @/.snapshots subvolume and add the fstab entry first"
fi

sudo systemctl daemon-reload
sudo systemctl enable snapper-cleanup.timer
sudo systemctl enable --now snapper-systemd-boot.path
sudo /usr/local/bin/snapper-systemd-boot.sh
ok "snapper cleanup timer + snapshot boot entries"

# Snapshots created without a cleanup algorithm are never pruned.
if sudo snapper -c root list 2>/dev/null | tail -n +3 | awk -F'│' '{gsub(/ /,"",$6); if ($6=="" && $1+0>0) n++} END{exit !(n>0)}'; then
  warn "some snapshots have no cleanup algorithm and will never be pruned — see MANUAL-CHECKLIST.md §6"
fi
