#!/usr/bin/env bash
# Second, deeper pass. Still reversible (logged into backup/actions.log).
set -uo pipefail
cd "$(dirname "$0")/.."
ACTIONS="backup/actions.log"
touch "$ACTIONS"
adb wait-for-device >/dev/null 2>&1 || { echo "no device"; exit 1; }

present() {
  local list
  list=$(adb shell pm list packages 2>/dev/null | tr -d '\r')
  grep -qx "package:$1" <<< "$list"
}

REMOVE=(
  com.miui.aod
  com.xiaomi.simactivate.service
  com.xiaomi.ugd
  com.xiaomi.continuity.sdkapp
  com.google.android.hotwordenrollment.okgoogle
  com.google.android.hotwordenrollment.xgoogle
  com.google.android.googlequicksearchbox
  com.google.android.youtube
  com.google.android.marvin.talkback
  com.google.android.accessibility.switchaccess
  com.google.android.printservice.recommendation
  com.google.android.federatedcompute
  com.google.android.ondevicepersonalization.services
  com.google.mainline.telemetry
  com.google.android.healthconnect.controller
  com.google.android.health.connect.backuprestore
  com.google.android.gms.supervision
  com.google.android.devicelockcontroller
  com.google.android.ambient.streaming
)

for pkg in "${REMOVE[@]}"; do
  if ! present "$pkg"; then continue; fi
  out=$(adb shell pm uninstall --user 0 "$pkg" 2>&1 | tr -d '\r')
  if echo "$out" | grep -q Success; then
    echo "removed  $pkg"
    echo "install $pkg" >> "$ACTIONS"
  else
    echo "skipped  $pkg ($out)"
  fi
done
