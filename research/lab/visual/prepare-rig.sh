#!/bin/bash
# prepare-rig.sh - HOST side, as root: turn a rig built by ../rig/00-build-rig.sh into the visual rig. Safe to run again (needed after every kwin update).
set -euo pipefail
HERE=$(cd "$(dirname "$(readlink -f "$0")")" && pwd); : "${LAB:?set LAB to the rig directory}"; R=${RIG_ROOT:-$LAB/root.x86_64}; S=${RIG_SHARE:-$LAB/share}
"$HERE/../rig/rig.sh" --root pacman -S --noconfirm --needed --disable-download-timeout gcc wayland wayland-protocols plasma-wayland-protocols dolphin konsole systemsettings python-pillow python-numpy imagemagick
setcap -r "$R/usr/bin/kwin_wayland" 2>/dev/null || true          # with a capability the loader ignores LD_PRELOAD
mkdir -p "$S"/{bin,homes,sessions,shots,repl,in,fix}; chown 1000:1000 "$S" "$S"/{bin,homes,sessions,shots,repl,in,fix}
"$HERE/../rig/rig.sh" /repo/visual/build-tools.sh
"$HERE/shoot.sh" --name smoke --out "$S/smoke"
if grep -q "Found no render device" "$S/sessions/smoke/kwin.log"; then echo "KWin does NOT composite"; exit 1; fi
[ -s "$S/smoke/desktop.png" ] && echo "OK: look at $S/smoke/desktop.png"
