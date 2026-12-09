#!/bin/bash
# Generate systemd-boot entries for existing snapper snapshots.
# Triggered by snapper-systemd-boot.path (plus the pacman hook); runs under
# root, so serialise concurrent invocations and write entries atomically.
set -eu
umask 022

ESP="/boot"
ENTRIES_DIR="$ESP/loader/entries"
KERNEL="/vmlinuz-linux"

exec 9>/run/lock/snapper-systemd-boot.lock
flock -n 9 || exit 0

# Auto-detected so a fresh install with a new disk works; fallback is the
# previous machine's UUID (reference only).
ROOT_UUID="$(findmnt -no UUID / 2>/dev/null || true)"
if [[ -z "$ROOT_UUID" ]]; then
  ROOT_UUID="86248124-9996-4f48-8c3f-ab4404f6f1f2"
fi

if [[ -f "$ESP/booster-linux.img" ]]; then
  INITRD="/booster-linux.img"
else
  INITRD="/initramfs-linux.img"
fi

xml_field() {  # xml_field FILE TAG
  sed -n "s:.*<$2>\(.*\)</$2>.*:\1:p" "$1" 2>/dev/null | head -n1
}

for entry in "$ENTRIES_DIR"/snapper-*.conf; do
  [[ -e "$entry" ]] || continue
  id="${entry##*/snapper-}"
  id="${id%.conf}"
  if [[ -d "/.snapshots/$id/snapshot" ]]; then
    continue
  fi
  rm -f "$entry"
  echo "Removed stale $entry"
done

for snap in /.snapshots/*/snapshot; do
  [[ -d "$snap" ]] || continue
  id="$(basename "$(dirname "$snap")")"
  [[ "$id" == "0" ]] && continue
  info="/.snapshots/$id/info.xml"
  [[ -f "$info" ]] || continue

  desc="$(xml_field "$info" description)"; desc="${desc:-snap $id}"
  date="$(xml_field "$info" date)"
  type="$(xml_field "$info" type)"; type="${type:-single}"

  tmp="$(mktemp "$ENTRIES_DIR/.snapper-$id.XXXXXX")"
  cat > "$tmp" <<EOF
title   Snapper $id ($type) $date - $desc
linux   $KERNEL
initrd  $INITRD
options root=UUID=$ROOT_UUID rw rootflags=subvol=@/.snapshots/$id/snapshot console=tty1
sort-key snapper
EOF
  mv -f "$tmp" "$ENTRIES_DIR/snapper-$id.conf"
done
