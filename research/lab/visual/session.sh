#!/bin/bash
# session.sh - headless Plasma Wayland session that really renders (llvmpipe), for screenshots. Runs INSIDE the rig.
#
#   rig.sh /repo/visual/session.sh NAME WIDTHxHEIGHT[@SCALE] SCENE [ARGS...]
#
# NAME: throwaway HOME /lab/homes/NAME (kept between runs; FRESH=1 wipes it), logs in /lab/sessions/NAME.
# SCENE: script run inside the session; it gets the helpers of lib.sh (source /repo/visual/lib.sh).
# Knobs: FRESH=1  FIXTURE=dir (copied over HOME before the start)  PRE=script (runs offscreen before the session)
#        KDED=1  NO_SHELL=1  QUICK_BACKEND=software  KWIN_LOG_DEBUG=1  GREETER... (see scenes)
# Differences from ../rig/session.sh: kwin gets the fake-udmabuf preload so that it composites, the privileged protocols
# (screenshot, fake input) are open, and a real exit status is returned.
set -u
NAME=$1; GEOM=$2; SCENE=$3; shift 3
SIZE=${GEOM%@*}; SCALE=1; [ "$GEOM" != "$SIZE" ] && SCALE=${GEOM#*@}
export HOME=/lab/homes/$NAME; LOG=/lab/sessions/$NAME
[ "${FRESH:-0}" = 1 ] && rm -rf "$HOME"
rm -rf "$LOG"; mkdir -p "$HOME" "$LOG"
[ -n "${FIXTURE:-}" ] && cp -rT "$FIXTURE" "$HOME"
export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share XDG_CACHE_HOME=$HOME/.cache XDG_STATE_HOME=$HOME/.local/state
mkdir -p "$XDG_CONFIG_HOME/kdedefaults" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
# lowest layer: rig-only defaults (KWin leaves blur off by itself on software rendering; a user value still wins)
export XDG_CONFIG_DIRS=$XDG_CONFIG_HOME/kdedefaults:/etc/xdg:/repo/visual/rigconf
export KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 KDE_SESSION_UID=$(id -u) XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland XDG_MENU_PREFIX=plasma- DESKTOP_SESSION=plasma
export SHELL=/bin/bash
export LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe QT_FORCE_STDERR_LOGGING=1
[ "${ANIM:-0}" = 1 ] && export KWIN_EFFECTS_FORCE_ANIMATIONS=1   # fades/scales are off on software rendering
export KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 KWIN_WAYLAND_NO_PERMISSION_CHECKS=1
[ -n "${QUICK_BACKEND:-}" ] && export QT_QUICK_BACKEND=$QUICK_BACKEND
export QT_LOGGING_RULES="${QT_LOGGING_RULES:-*.debug=false;qt.qpa.wayland.warning=false}"
export RIG_W=${SIZE%x*} RIG_H=${SIZE#*x} RIG_SCALE=$SCALE RIG_LOG=$LOG RIG_SCENE=$SCENE
cd "$HOME"
if [ -n "${PRE:-}" ]; then QT_QPA_PLATFORM=offscreen dbus-run-session -- $PRE > "$LOG/pre.log" 2>&1 || { echo "SESSION: PRE failed" >&2; tail -5 "$LOG/pre.log" >&2; }; fi
exec dbus-run-session -- /bin/bash -c '
  LD_PRELOAD=/lab/bin/fake-udmabuf.so kwin_wayland --virtual --width "$RIG_W" --height "$RIG_H" --no-lockscreen --no-global-shortcuts --socket wayland-rig > "$RIG_LOG/kwin.log" 2>&1 &
  for i in $(seq 1 100); do [ -S "$XDG_RUNTIME_DIR/wayland-rig" ] && break; sleep 0.1; done
  [ -S "$XDG_RUNTIME_DIR/wayland-rig" ] || { echo "SESSION: kwin_wayland did not come up" >&2; tail -20 "$RIG_LOG/kwin.log" >&2; exit 90; }
  export WAYLAND_DISPLAY=wayland-rig QT_QPA_PLATFORM=wayland
  dbus-update-activation-environment --all > /dev/null 2>&1
  if [ "$RIG_SCALE" != 1 ]; then kscreen-doctor "output.Virtual-0.scale.$RIG_SCALE" > /dev/null 2>&1; sleep 1; fi
  [ "${KDED:-0}" = 1 ] && { kded6 > "$RIG_LOG/kded6.log" 2>&1 & }
  if [ "${NO_SHELL:-0}" != 1 ]; then
    plasmashell --no-respawn > "$RIG_LOG/plasmashell.log" 2>&1 &
    for i in $(seq 1 300); do qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 && break; sleep 0.2; done
    qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 || { echo "SESSION: plasmashell did not register" >&2; tail -30 "$RIG_LOG/plasmashell.log" >&2; exit 91; }
  fi
  "$RIG_SCENE" "$@"
' session "$@"
