#!/usr/bin/env bash
# Samba account setup. The service is started manually, never at boot.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Samba setup"

if getent group sambauser >/dev/null; then
  skip "sambauser group"
else
  sudo groupadd -r sambauser
  ok "sambauser group created"
fi

if user_in_group sambauser; then
  skip "$TARGET_USER already in sambauser"
else
  sudo gpasswd -a "$TARGET_USER" sambauser
  ok "$TARGET_USER added to sambauser"
fi

if sudo pdbedit -L 2>/dev/null | cut -d: -f1 | grep -qx "$TARGET_USER"; then
  skip "samba password already set for $TARGET_USER"
elif [[ -t 0 ]]; then
  if sudo smbpasswd -a "$TARGET_USER"; then
    ok "samba password set for $TARGET_USER"
  else
    warn "could not set samba password — run 'sudo smbpasswd -a $TARGET_USER'"
  fi
else
  warn "no TTY — run 'sudo smbpasswd -a $TARGET_USER' manually"
fi

ok "share is @sambauser-only (guest access disabled in smb.conf)"
echo "    Start manually with: sudo systemctl start smb nmb"
