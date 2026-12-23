#!/usr/bin/env bash
# tier 1: ads, telemetry, stores, test tools, media apps.
source "$(dirname "$0")/_common.sh"
need_device
apply_list lists/light.txt
