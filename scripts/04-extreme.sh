#!/usr/bin/env bash
# tier 3: strips the phone to a shell. read lists/extreme.txt first.
source "$(dirname "$0")/_common.sh"
need_device
echo "this removes play services, play store, dialer, contacts, gallery, sms."
echo "many apps will stop working. type 'yes' to continue."
read -r answer
[ "$answer" = "yes" ] || { echo "aborted"; exit 1; }
apply_list lists/extreme.txt
