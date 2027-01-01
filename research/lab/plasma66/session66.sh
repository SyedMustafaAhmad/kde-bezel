#!/bin/bash
# session66.sh - variant of ../rig/session.sh for the Plasma 6.6 rig. XVFB=1 runs KWin as a window inside Xvfb, so that
# shot66.sh can capture real full-desktop pictures (KWin 6.6 composites with QPainter without any GPU or udmabuf).
# bring up a headless Plasma Wayland session inside the rig and run a script in it.
#
#   rig.sh /repo/rig/session.sh NAME WIDTHxHEIGHT[@SCALE] INNER_SCRIPT [ARGS...]
#
# NAME selects the throwaway HOME (/lab/homes/NAME, created if missing; set FRESH=1 to wipe it first)
# and the log directory (/lab/sessions/NAME). INNER_SCRIPT runs with the session's environment
# (WAYLAND_DISPLAY, DBUS_SESSION_BUS_ADDRESS, XDG_CONFIG_DIRS with kdedefaults first, ...).
# WIDTHxHEIGHT is the pixel mode of the virtual output; @SCALE (e.g. @1.5) is applied with kscreen-doctor; ROTATE=right|left|inverted.
# Environment knobs: FRESH=1, PRE=script (runs before the session starts), STRACE=1 (trace file opens of plasmashell), NO_SHELL=1 (do not start plasmashell), KWIN_COMPOSE (O2 = OpenGL via llvmpipe, Q = QPainter),
#                    QUICK_BACKEND (empty = OpenGL via llvmpipe, "software" = Qt Quick software renderer), KDED=1 (start kded6).
set -u
NAME=$1; GEOM=$2; INNER=$3; shift 3
SIZE=${GEOM%@*}; SCALE=1; [ "$GEOM" != "$SIZE" ] && SCALE=${GEOM#*@}
W=${SIZE%x*}; H=${SIZE#*x}
export HOME=/lab/homes/$NAME
LOG=/lab/sessions/$NAME
[ "${FRESH:-0}" = 1 ] && rm -rf "$HOME"
mkdir -p "$HOME" "$LOG"
export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share XDG_CACHE_HOME=$HOME/.cache XDG_STATE_HOME=$HOME/.local/state
mkdir -p "$XDG_CONFIG_HOME/kdedefaults" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
# What startplasma does (plasma-workspace/startkde/startplasma.cpp, setupPlasmaEnvironment):
export XDG_CONFIG_DIRS=$XDG_CONFIG_HOME/kdedefaults:/etc/xdg
export KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 KDE_SESSION_UID=$(id -u) XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland XDG_MENU_PREFIX=plasma-
export DESKTOP_SESSION=plasma
# No GPU here: Mesa llvmpipe.
export LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe
# Arch builds Qt with journald support: without this, nothing reaches the log files.
export QT_FORCE_STDERR_LOGGING=1
[ -n "${KWIN_COMPOSE:-}" ] && export KWIN_COMPOSE
[ -n "${QUICK_BACKEND:-}" ] && export QT_QUICK_BACKEND=$QUICK_BACKEND
export QT_LOGGING_RULES="${QT_LOGGING_RULES:-*.debug=false;org.kde.plasmashell.debug=true;qt.qpa.wayland.warning=false}"
export RIG_W=$W RIG_H=$H RIG_SCALE=$SCALE RIG_LOG=$LOG RIG_INNER=$INNER
cd "$HOME"
# PRE=/path/to/script runs before anything is started (use it to pre-install packages into the fresh HOME).
if [ -n "${PRE:-}" ]; then QT_QPA_PLATFORM=offscreen "$PRE" > "$LOG/pre.log" 2>&1 || { echo "SESSION: PRE script failed" >&2; tail -5 "$LOG/pre.log" >&2; }; fi
exec dbus-run-session -- /bin/bash -c '
  if [ "${XVFB:-0}" = 1 ]; then
    mkdir -p /tmp/fb; Xvfb :7 -screen 0 "${RIG_W}x${RIG_H}x24" -fbdir /tmp/fb -nolisten tcp > "$RIG_LOG/xvfb.log" 2>&1 &
    for i in $(seq 1 50); do [ -S /tmp/.X11-unix/X7 ] && break; sleep 0.1; done
    kwin_wayland --x11-display :7 --width "$RIG_W" --height "$RIG_H" --no-lockscreen --no-global-shortcuts --socket wayland-rig > "$RIG_LOG/kwin.log" 2>&1 &
  else
    kwin_wayland --virtual --width "$RIG_W" --height "$RIG_H" --no-lockscreen --no-global-shortcuts --socket wayland-rig > "$RIG_LOG/kwin.log" 2>&1 &
  fi
  KWIN_PID=$!
  for i in $(seq 1 100); do [ -S "$XDG_RUNTIME_DIR/wayland-rig" ] && break; sleep 0.1; done
  if ! [ -S "$XDG_RUNTIME_DIR/wayland-rig" ]; then echo "SESSION: kwin_wayland did not come up" >&2; tail -20 "$RIG_LOG/kwin.log" >&2; exit 90; fi
  export WAYLAND_DISPLAY=wayland-rig QT_QPA_PLATFORM=wayland
  # D-Bus activated helpers (kactivitymanagerd, kded6, portals) need the display variables too; startplasma does the same.
  dbus-update-activation-environment --all > /dev/null 2>&1
  # The --scale option of kwin_wayland only multiplies the mode size (tested on 6.8.4); a real HiDPI output is emulated by
  # keeping WIDTHxHEIGHT as the pixel mode and setting the output scale afterwards, as a user would in System Settings.
  if [ "$RIG_SCALE" != 1 ]; then kscreen-doctor "output.Virtual-0.scale.$RIG_SCALE" > /dev/null 2>&1; sleep 1; fi
  [ -n "${ROTATE:-}" ] && { kscreen-doctor "output.Virtual-0.rotation.$ROTATE" > /dev/null 2>&1; sleep 1; }
  [ "${KDED:-0}" = 1 ] && { kded6 > "$RIG_LOG/kded6.log" 2>&1 & }
  if [ "${NO_SHELL:-0}" != 1 ]; then
    if [ "${STRACE:-0}" = 1 ]; then
      strace -f -qq -e trace=openat,execve -o "$RIG_LOG/plasmashell.strace" plasmashell --no-respawn > "$RIG_LOG/plasmashell.log" 2>&1 &
    else
      plasmashell --no-respawn > "$RIG_LOG/plasmashell.log" 2>&1 &
    fi
    for i in $(seq 1 300); do
      qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 && break; sleep 0.2
    done
    qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 || { echo "SESSION: plasmashell did not register on the bus" >&2; tail -30 "$RIG_LOG/plasmashell.log" >&2; exit 91; }
  fi
  "$RIG_INNER" "$@"; RC=$?
  exit $RC
' session "$@"
