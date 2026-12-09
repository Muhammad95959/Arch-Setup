#!/usr/bin/env bash
# ===============================================================
# Arch Linux post-install entry point.
#
# Every step lives in its own module under scripts/ and is
# idempotent, so the whole set can be re-run at any time.
# See README.md for the layout and MANUAL-CHECKLIST.md for the
# steps that stay manual (secrets, partitioning, bootloader).
# ===============================================================
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$REPO_ROOT/lib/common.sh"

usage() {
  cat <<'EOF'
Usage: ./post-install.sh [options]

Options:
  --list            list the available modules and exit
  --only N[,N...]   run only these module numbers (e.g. --only 25,30)
  --from N          run every module starting at number N (e.g. --from 65)
  --dry-run         print what would run, change nothing
  -h, --help        show this help

Modules are scripts/NN-name.sh, executed in numeric order.
EOF
}

LIST=0
ONLY=()
FROM=""

while (($#)); do
  case "$1" in
    --list) LIST=1 ;;
    --only)
      [[ -n "${2:-}" ]] || die "--only needs a value"
      # shellcheck disable=SC2206
      ONLY+=(${2//,/ })
      shift
      ;;
    --from)
      [[ -n "${2:-}" ]] || die "--from needs a value"
      FROM="$2"
      shift
      ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1 (see --help)" ;;
  esac
  shift
done
export DRY_RUN

mapfile -t MODULES < <(find "$REPO_ROOT/scripts" -maxdepth 1 -type f -name '[0-9][0-9]-*.sh' | sort)
((${#MODULES[@]})) || die "no modules found in $REPO_ROOT/scripts"

if ((LIST)); then
  for m in "${MODULES[@]}"; do printf '  %s\n' "$(basename "$m")"; done
  exit 0
fi

selected=()
matches() {  # matches BASE NUM PATTERN
  if [[ "$3" =~ ^[0-9]+$ ]]; then
    [[ "$2" == "$(printf '%02d' "$3")" ]]
  else
    [[ "$1" == "$3"* ]]
  fi
}
for m in "${MODULES[@]}"; do
  base="$(basename "$m")"
  num="${base:0:2}"
  if ((${#ONLY[@]})); then
    for n in "${ONLY[@]}"; do
      if matches "$base" "$num" "$n"; then
        selected+=("$m")
        break
      fi
    done
  elif [[ -n "$FROM" && "$num" < "$(printf '%02d' "$FROM")" ]]; then
    continue
  else
    selected+=("$m")
  fi
done

((${#selected[@]})) || die "no modules matched the selection"

if ((DRY_RUN)); then
  log "Dry run — ${#selected[@]} module(s) would execute as $TARGET_USER ($TARGET_HOME)"
  for m in "${selected[@]}"; do
    printf '  \033[1m%s\033[0m — %s\n' "$(basename "$m")" \
      "$(sed -n '2s/^#[[:space:]]*//p' "$m")"
  done
  exit 0
fi

log "Running ${#selected[@]} module(s) as $TARGET_USER ($TARGET_HOME)"

for m in "${selected[@]}"; do
  printf '\n\033[1;35m──────── %s ────────\033[0m\n' "$(basename "$m")"
  bash "$m"
done

log "All selected modules finished."
echo "    Re-login or reboot so new groups (libvirt, flutter, sambauser) apply."
