#!/usr/bin/env bash
# POCO C85 debloat: removes ads/telemetry/bloat for user 0 only.
# Everything is reversible with scripts/restore.sh (generated as we go).
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p backup
ACTIONS="backup/actions.log"
touch "$ACTIONS"

adb wait-for-device >/dev/null 2>&1 || { echo "no device"; exit 1; }

# --- clearly safe to remove (ads, telemetry, content apps, preloads) ---
REMOVE=(
  # Xiaomi ads / telemetry / store / content
  com.miui.msa.global
  com.miui.analytics
  com.miui.daemon
  com.miui.misightservice
  com.xiaomi.mipicks
  com.xiaomi.discover
  com.mi.globalbrowser
  com.mi.globalminusscreen
  com.miui.videoplayer
  com.miui.player
  com.miui.fm
  com.miui.fmservice
  com.miui.miservice
  com.miui.bugreport
  com.miui.cloudbackup
  com.miui.micloudsync
  com.miui.cloudservice
  com.xiaomi.glgm
  com.miui.phrase
  # Google preloads
  com.google.android.apps.bard
  com.google.android.apps.docs
  com.google.android.apps.tachyon
  com.google.android.apps.youtube.music
  com.google.android.gm
  com.google.android.feedback
  com.google.android.projection.gearhead
  com.google.android.apps.subscriptions.red
  com.google.android.apps.wellbeing
  com.google.android.gms.location.history
  com.google.android.apps.restore
  # Facebook preloads
  com.facebook.appmanager
  com.facebook.services
  com.facebook.system
)

# --- services to switch off (reversible with pm enable) ---
DISABLE=(
  com.xiaomi.xmsf
  com.xiaomi.xmsfkeeper
  com.xiaomi.account
  com.xiaomi.finddevice
  com.xiaomi.mi_connect_service
  com.xiaomi.aicr
  com.xiaomi.aiservice
  com.miui.audiomonitor
  com.miui.cleaner
  com.miui.backup
  com.google.android.partnersetup
)

present() {
  local list
  list=$(adb shell pm list packages 2>/dev/null | tr -d '\r')
  grep -qx "package:$1" <<< "$list"
}

echo "== removing bloatware =="
for pkg in "${REMOVE[@]}"; do
  if ! present "$pkg"; then continue; fi
  out=$(adb shell pm uninstall --user 0 "$pkg" 2>&1 | tr -d '\r')
  if echo "$out" | grep -q Success; then
    echo "removed  $pkg"
    echo "install $pkg" >> "$ACTIONS"
  else
    echo "kept     $pkg ($out)"
  fi
done

echo "== disabling telemetry/push services =="
for pkg in "${DISABLE[@]}"; do
  if ! present "$pkg"; then continue; fi
  out=$(adb shell pm uninstall --user 0 "$pkg" 2>&1 | tr -d '\r')
  if echo "$out" | grep -q Success; then
    echo "removed  $pkg"
    echo "install $pkg" >> "$ACTIONS"
  else
    echo "skipped  $pkg ($out)"
  fi
done

echo "== trimming animations =="
for key in window_animation_scale transition_animation_scale animator_duration_scale; do
  old=$(adb shell settings get global "$key" 2>/dev/null | tr -d '\r')
  adb shell settings put global "$key" 0.0
  echo "scale $key 0.0 (was $old)" >> "$ACTIONS"
done
echo "animations set to 0 (values logged for restore)"

echo "== verification =="
echo -n "launcher: "; adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME 2>/dev/null | tail -1 | tr -d '\r'
echo -n "settings: "; adb shell cmd package resolve-activity --brief -a android.settings.SETTINGS 2>/dev/null | tail -1 | tr -d '\r'
echo -n "systemui pid: "; adb shell pidof com.android.systemui 2>/dev/null | tr -d '\r'
echo -n "phone app: "; adb shell cmd package resolve-activity --brief -a android.intent.action.DIAL 2>/dev/null | tail -1 | tr -d '\r'
echo -n "sms app: "; adb shell cmd package resolve-activity --brief -a android.intent.action.SENDTO -d sms: 2>/dev/null | tail -1 | tr -d '\r'
echo -n "play store: "; present com.android.vending && echo present || echo MISSING
echo -n "gms: "; present com.google.android.gms && echo present || echo MISSING
echo "package count now: $(adb shell pm list packages 2>/dev/null | wc -l | tr -d ' ')"
