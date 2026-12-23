#!/usr/bin/env bash
# shows what the phone looks like before you touch anything.
source "$(dirname "$0")/_common.sh"
need_device
echo "model:  $(adb shell getprop ro.product.model </dev/null | tr -d '\r')"
echo "build:  $(adb shell getprop ro.build.display.id </dev/null | tr -d '\r')"
echo "android:$(adb shell getprop ro.build.version.release </dev/null | tr -d '\r')"
echo "patch:  $(adb shell getprop ro.build.version.security_patch </dev/null | tr -d '\r')"
echo "packages: $(adb shell pm list packages </dev/null | wc -l)"
adb shell dumpsys battery </dev/null | grep -E 'level' | head -1
