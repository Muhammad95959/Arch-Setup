#!/usr/bin/env bash
# Official-repo packages. AUR-only names in this list are resolved by paru.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

pkg_install "$REPO_ROOT/native-packages.txt"
