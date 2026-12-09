#!/usr/bin/env bash
# DotFiles: clone and stow into $HOME. Secrets are never part of this.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "DotFiles"

DOTFILES="$TARGET_HOME/DotFiles"

if [[ -d "$DOTFILES/.git" ]]; then
  skip "DotFiles already cloned"
else
  git clone https://github.com/Muhammad95959/DotFiles.git "$DOTFILES"
  ok "DotFiles cloned to $DOTFILES"
fi

command -v stow >/dev/null || die "stow missing (should come from native-packages.txt)"

# Pre-create package dirs so stow links the files inside them, never the
# directories themselves (a fresh $HOME may not have ~/.config at all).
mkdir -p "$TARGET_HOME/.config" "$TARGET_HOME/.local/share"
if ( cd "$DOTFILES" &&
     for src in .config/*/ .local/share/*/; do
       [[ -d "$src" ]] || continue
       mkdir -p "$TARGET_HOME/$src"
     done &&
     stow --no-folding --restow --target="$TARGET_HOME" . ); then
  ok "DotFiles stowed into $TARGET_HOME"
else
  warn "stow reported conflicts — resolve them, then re-run: ./post-install.sh --only 85"
fi
