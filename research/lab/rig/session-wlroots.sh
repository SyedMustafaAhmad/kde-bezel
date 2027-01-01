#!/bin/bash
# session-wlroots.sh - FALLBACK renderer for machines where KWin cannot composite (no DRM render node, no /dev/udmabuf).
# Runs labwc (wlroots, headless backend, pixman software renderer) so that grim can take screenshots of ordinary
# KDE applications and System Settings modules. This is NOT a Plasma session: no KWin (so no KWin decorations or effects)
# and no plasmashell (it needs KWin). Useful for application-level previews: colours, widget style, icons, fonts.
#
#   rig.sh /repo/rig/session-wlroots.sh NAME WIDTHxHEIGHT[@SCALE] INNER_SCRIPT [ARGS...]
set -u
NAME=$1; GEOM=$2; INNER=$3; shift 3
SIZE=${GEOM%@*}; SCALE=1; [ "$GEOM" != "$SIZE" ] && SCALE=${GEOM#*@}
export HOME=/lab/homes/$NAME
LOG=/lab/sessions/$NAME
[ "${FRESH:-0}" = 1 ] && [ -d "$HOME" ] && mv "$HOME" "/lab/homes/.old-$NAME-$$"
mkdir -p "$HOME" "$LOG"
export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share XDG_CACHE_HOME=$HOME/.cache XDG_STATE_HOME=$HOME/.local/state
mkdir -p "$XDG_CONFIG_HOME/kdedefaults" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
export XDG_CONFIG_DIRS=$XDG_CONFIG_HOME/kdedefaults:/etc/xdg
export KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 KDE_SESSION_UID=$(id -u) XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland XDG_MENU_PREFIX=plasma-
export QT_FORCE_STDERR_LOGGING=1 LIBGL_ALWAYS_SOFTWARE=1
export QT_QUICK_BACKEND=${QUICK_BACKEND-software}
export WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman WLR_HEADLESS_OUTPUTS=1
export RIG_SIZE=$SIZE RIG_SCALE=$SCALE RIG_LOG=$LOG RIG_INNER=$INNER
cd "$HOME"
if [ -n "${PRE:-}" ]; then QT_QPA_PLATFORM=offscreen "$PRE" > "$LOG/pre.log" 2>&1; fi
exec dbus-run-session -- /bin/bash -c '
  labwc > "$RIG_LOG/labwc.log" 2>&1 &
  for i in $(seq 1 100); do ls "$XDG_RUNTIME_DIR"/wayland-[0-9] > /dev/null 2>&1 && break; sleep 0.1; done
  export WAYLAND_DISPLAY=$(basename "$(ls "$XDG_RUNTIME_DIR"/wayland-[0-9] | head -1)") QT_QPA_PLATFORM=wayland
  wlr-randr --output HEADLESS-1 --custom-mode "$RIG_SIZE" --scale "$RIG_SCALE" > "$RIG_LOG/wlr-randr.log" 2>&1
  dbus-update-activation-environment --all > /dev/null 2>&1
  [ "${KDED:-1}" = 1 ] && { kded6 > "$RIG_LOG/kded6.log" 2>&1 & }
  # plasmashell 6.8 needs KWin (screen order comes from KWin) and segfaults here, so it is opt-in: SHELL_TOO=1
  if [ "${SHELL_TOO:-0}" = 1 ]; then
    plasmashell --no-respawn > "$RIG_LOG/plasmashell.log" 2>&1 &
    for i in $(seq 1 300); do qdbus6 org.kde.plasmashell /PlasmaShell > /dev/null 2>&1 && break; sleep 0.2; done
  fi
  "$RIG_INNER" "$@"
' session "$@"
