#!/bin/bash
# 01-kubuntu-copy.sh - second root with Kubuntu's desktop defaults on top of the rig made by 00-build-rig66.sh (root; about 2.5 GB more)
set -euo pipefail
. "$(dirname "$(readlink -f "$0")")/env.sh"
[ -d "$LAB66/root-kubuntu" ] || cp -a -x "$LAB66/root" "$LAB66/root-kubuntu"
mkdir -p "$LAB66/share-kubuntu"; cp -r "$LAB66/share/v2" "$LAB66/share/f66" "$LAB66/share-kubuntu/"; chown -R 1000:1000 "$LAB66/share-kubuntu"
export RIG_ROOT=$LAB66/root-kubuntu RIG_SHARE=$LAB66/share-kubuntu
"$RIG" --root /usr/bin/env PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin DEBIAN_FRONTEND=noninteractive \
  apt-get install -y kubuntu-settings-desktop kubuntu-wallpapers plasma-session-wayland xwayland
"$RIG" --root /repo/plasma66/f6-prepare.sh
