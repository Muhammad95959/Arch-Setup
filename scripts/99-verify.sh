#!/usr/bin/env bash
# Post-install report: packages, units, theme, snapshots, boot entries.
# Always exits 0 — this is diagnostics, not a gate.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Verification"

missing="$(comm -23 \
  <(sort "$REPO_ROOT/native-packages.txt" "$REPO_ROOT/aur-packages.txt" | sort -u) \
  <(pacman -Qqe | sort) || true)"
if [[ -n "$missing" ]]; then
  warn "listed but not explicitly installed:"
  printf '%s\n' "$missing" | sed 's/^/      /'
else
  ok "every listed package is installed"
fi

failed="$(systemctl --failed --no-legend | awk '{print $1}' || true)"
if [[ -n "$failed" ]]; then
  warn "failed units: $failed"
else
  ok "no failed units"
fi

log "Enabled units"
for svc in greetd kanata.service systemd-timesyncd switch-to-tty1-shutdown.service \
           start-services.service snapper-cleanup.timer snapper-systemd-boot.path \
           paccache.timer; do
  if systemctl is-enabled --quiet "$svc" 2>/dev/null; then
    ok "$svc"
  else
    warn "$svc not enabled"
  fi
done

log "State"
printf '    gtk-theme : %s\n' "$(gsettings get org.gnome.desktop.interface gtk-theme)"
printf '    hostname  : %s\n' "$(hostnamectl --static)"
printf '    user      : %s (%s)\n' "$TARGET_USER" "$(id -nG "$TARGET_USER" | tr ' ' ',')"

if findmnt -no FSTYPE / | grep -qx btrfs; then
  snaps=0
  if snap_list="$(sudo snapper -c root list 2>/dev/null)"; then
    snaps="$(printf '%s\n' "$snap_list" | tail -n +3 | wc -l)"
  fi
  printf '    snapshots : %s\n' "$snaps"
  printf '    root free : %s\n' "$(df -h --output=avail / 2>/dev/null | tail -n1 | tr -d ' ')"
  if (( snaps > 20 )); then
    warn "more than 20 snapshots — see MANUAL-CHECKLIST.md §6"
  fi
fi

printf '    boot entries: %s\n' "$(ls /boot/loader/entries 2>/dev/null | wc -l)"
ok "done — re-login or reboot to apply group changes"
exit 0
