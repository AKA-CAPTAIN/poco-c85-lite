#!/usr/bin/env bash
# shared helpers, sourced by the tier scripts. not run directly.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
mkdir -p backup
ACTIONS="backup/actions.log"
touch "$ACTIONS"

need_device() {
  adb wait-for-device >/dev/null 2>&1 || { echo "no device"; exit 1; }
  adb get-state 2>/dev/null | grep -q device || { echo "device not ready (unauthorized?)"; exit 1; }
}

apply_list() {
  local list="$1" ok=0 skip=0 pkg
  [ -f "$list" ] || { echo "missing $list"; return 1; }
  while IFS= read -r pkg; do
    [[ -z "$pkg" || "$pkg" == \#* ]] && continue
    if adb shell pm uninstall --user 0 "$pkg" </dev/null 2>/dev/null | grep -q Success; then
      echo "removed $pkg" | tee -a "$ACTIONS"
      ok=$((ok+1))
    else
      echo "skip    $pkg"
      skip=$((skip+1))
    fi
  done < "$list"
  echo "done: $ok removed, $skip skipped ($list)"
}
