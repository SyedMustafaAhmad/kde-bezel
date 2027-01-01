#!/bin/bash
# shoot.sh - HOST side: one command from "fixture home + resolution + scale + theme + scene" to PNG files.
#
#   shoot.sh [--name N] [--fixture DIR] [--size WxH] [--scale S] [--theme LOOKANDFEEL_ID] [--scene SCRIPT] [--out DIR] [--keep] [-- SCENE ARGS]
#
# --fixture  directory copied over an empty HOME (put .local/share/... and .config/... in it)
# --theme    applied with plasma-apply-lookandfeel before the session starts
# --scene    script run inside the session (default: scene-desktop.sh = wait, one full screenshot "desktop.png")
# --out      receives every PNG/TXT the scene wrote to $OUT
# --keep     keep the HOME of an earlier run with the same name
# Needs LAB (see rig.sh), the rig with fake-udmabuf.so built (build-tools.sh) and no capability on kwin_wayland.
set -euo pipefail
HERE=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
NAME=shoot FIX= SIZE=2256x1504 SCALE=1.5 THEME= SCENE=$HERE/scene-desktop.sh OUTD= FRESH=1
while [ $# -gt 0 ]; do case $1 in
  --name) NAME=$2; shift 2;; --fixture) FIX=$2; shift 2;; --size) SIZE=$2; shift 2;; --scale) SCALE=$2; shift 2;;
  --theme) THEME=$2; shift 2;; --scene) SCENE=$2; shift 2;; --out) OUTD=$2; shift 2;; --keep) FRESH=0; shift;;
  --) shift; break;; *) echo "unknown option $1" >&2; exit 2;; esac; done
SHARE=${RIG_SHARE:-$LAB/share}; IN=$SHARE/in/$NAME; rm -rf "$IN" "$SHARE/shots/$NAME"; mkdir -p "$IN" "$SHARE/shots/$NAME"
[ -n "$FIX" ] && { cp -r "$FIX" "$IN/fixture"; chown -R 1000:1000 "$IN"; }
cp "$SCENE" "$IN/scene.sh"; chmod 755 "$IN/scene.sh"; chown 1000:1000 "$SHARE/shots/$NAME" "$SHARE/in" "$SHARE"
timeout "${SHOOT_TIMEOUT:-400}" nice -n 10 "$HERE/../rig/rig.sh" /usr/bin/env FRESH=$FRESH KDED="${KDED:-1}" OUT="/lab/shots/$NAME" \
  ${FIX:+FIXTURE=/lab/in/$NAME/fixture} ${THEME:+PRE="plasma-apply-lookandfeel -a $THEME"} ${EXTRA_ENV:-} \
  /repo/visual/session.sh "$NAME" "$SIZE@$SCALE" "/lab/in/$NAME/scene.sh" "$@" 2> "$SHARE/shots/$NAME/stderr.log" || echo "shoot: exit $?" >&2
[ -n "$OUTD" ] && { mkdir -p "$OUTD"; cp "$SHARE/shots/$NAME/"*.{png,txt} "$OUTD/" 2>/dev/null || true; }
ls "$SHARE/shots/$NAME"
