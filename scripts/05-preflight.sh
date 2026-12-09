#!/usr/bin/env bash
# Guard rails: fail before touching anything if the environment is wrong.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Pre-flight checks"

[[ $EUID -ne 0 ]] || die "Run as your user, not root — the script calls sudo itself."
[[ -n "$TARGET_HOME" && -d "$TARGET_HOME" ]] || die "home directory for '$TARGET_USER' not found"
command -v sudo >/dev/null || die "sudo missing (it comes from base-devel)"
command -v pacman >/dev/null || die "pacman missing — is this Arch?"
[[ -d "$ROOT_DIR" ]] || die "root/ overlay missing at $ROOT_DIR"
[[ -f "$REPO_ROOT/native-packages.txt" ]] || die "package lists missing"

if findmnt -no FSTYPE / | grep -qx btrfs; then
  ok "root filesystem is btrfs"
else
  warn "root is not btrfs — snapper/boot-entry module will be skipped"
fi

if [[ -d /boot/loader ]]; then
  ok "systemd-boot found at /boot"
else
  warn "/boot/loader missing — run 'bootctl install' first (MANUAL-CHECKLIST.md §1)"
fi

if [[ -e /etc/fstab ]] && ! grep -q 'subvol=/@' /etc/fstab; then
  warn "/etc/fstab has no btrfs subvol mounts — did you copy templates/fstab.example?"
fi

ok "pre-flight passed (user=$TARGET_USER, home=$TARGET_HOME)"
