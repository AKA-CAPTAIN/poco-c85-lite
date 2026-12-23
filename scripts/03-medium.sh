#!/usr/bin/env bash
# tier 2: google user apps and optional services.
source "$(dirname "$0")/_common.sh"
need_device
apply_list lists/medium.txt
