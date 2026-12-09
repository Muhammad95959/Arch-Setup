#!/usr/bin/env bash
# AUR packages.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

pkg_install "$REPO_ROOT/aur-packages.txt"
