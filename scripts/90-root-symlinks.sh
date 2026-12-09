#!/usr/bin/env bash
# Root's config symlinks. Run after DotFiles so the targets exist.
# NOTE: these point root at user-writable files, so anything user-owned is
# effectively trusted as root when root runs it (zsh, nvim, yazi). That is a
# deliberate convenience trade-off — see README.md "Known trade-offs".
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Root user symlinks"

sudo bash -s -- "$TARGET_HOME" "$TARGET_USER" <<'ROOT'
set -euo pipefail
TARGET_HOME=$1
TARGET_USER=$2

mkdir -p /root/.config /root/.local/share
rm -rf \
  /root/.local/share/nvim /root/.local/share/fonts /root/.local/share/themes \
  /root/.config/nvim /root/.config/zsh \
  /root/.config/gtk-{2,3,4}.0 \
  /root/.config/{kanata,yazi} \
  /root/.zshenv /root/.zshrc \
  /root/.fonts /root/.icons /root/.themes

for d in gtk-2.0 gtk-3.0 gtk-4.0 kanata nvim yazi zsh; do
  ln -sfn "$TARGET_HOME/.config/$d" /root/.config/
done
for d in fonts themes; do
  ln -sfn "$TARGET_HOME/.local/share/$d" /root/.local/share/
done
ln -sfn "$TARGET_HOME/.local/share/nvim" /root/.local/share/
ln -sfn "$TARGET_HOME/.zshenv" /root/

echo "    ✓ root symlinks → $TARGET_HOME (user $TARGET_USER)"
ROOT
