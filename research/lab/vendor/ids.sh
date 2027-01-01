#!/bin/bash
. /repo/vendor/vendor-tests.sh; plasma-apply-lookandfeel -a org.kde.breezedark.desktop --keep-auto >/dev/null 2>&1; sleep 1
echo "after picking Breeze Dark: active_id=$(active_id) vendor_id=$(vendor_id)"
echo "same call without the session's XDG_CONFIG_DIRS (ssh, cron): vendor_id=$(unset XDG_CONFIG_DIRS; vendor_id)"
echo "installed: $(plasma-apply-lookandfeel -l 2>/dev/null | tr '\n' ' ' | cut -c1-400)"
