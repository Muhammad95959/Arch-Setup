#!/usr/bin/env bash
# Login shell. /usr/bin/sh is owned by the dashbinsh package — never symlink it by hand.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

log "Shell configuration"

ZSH_PATH="$(command -v zsh || true)"
[[ -n "$ZSH_PATH" ]] || die "zsh missing (should come from native-packages.txt)"

if [[ "${SHELL:-}" == "$ZSH_PATH" ]]; then
  skip "default shell is zsh"
elif [[ -t 0 ]]; then
  if chsh -s "$ZSH_PATH"; then
    ok "default shell → zsh"
  else
    warn "chsh failed — run 'chsh -s $ZSH_PATH' manually"
  fi
else
  warn "no TTY — run 'chsh -s $ZSH_PATH' manually"
fi

if [[ "$(readlink -f /usr/bin/sh)" == */dash ]]; then
  ok "/usr/bin/sh → dash"
else
  warn "/usr/bin/sh is not dash — rebuild dashbinsh instead of creating the link by hand"
fi
