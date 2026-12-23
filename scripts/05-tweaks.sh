#!/usr/bin/env bash
# optional ui/memory tweaks: animations off, trim caches, drop background.
source "$(dirname "$0")/_common.sh"
need_device
adb shell settings put global window_animation_scale 0 </dev/null
adb shell settings put global transition_animation_scale 0 </dev/null
adb shell settings put global animator_duration_scale 0 </dev/null
adb shell am kill-all </dev/null
adb shell pm trim-caches 2G </dev/null
echo "animations off, caches trimmed, background killed"
