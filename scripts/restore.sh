#!/usr/bin/env bash
# brings back everything the tier scripts removed (or one tier: restore.sh light).
source "$(dirname "$0")/_common.sh"
need_device
case "${1:-all}" in
  light|medium|extreme) lists="lists/$1.txt" ;;
  all) lists="lists/light.txt lists/medium.txt lists/extreme.txt" ;;
  *) echo "usage: $0 [light|medium|extreme|all]"; exit 1 ;;
esac
for list in $lists; do
  while IFS= read -r pkg; do
    [[ -z "$pkg" || "$pkg" == \#* ]] && continue
    adb shell cmd package install-existing "$pkg" </dev/null >/dev/null 2>&1 \
      && echo "restored $pkg" || echo "skip $pkg"
  done < "$list"
done
adb shell settings put global window_animation_scale 1 </dev/null
adb shell settings put global transition_animation_scale 1 </dev/null
adb shell settings put global animator_duration_scale 1 </dev/null
echo "done"
