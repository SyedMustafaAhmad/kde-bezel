#!/bin/bash
# firstlogin.sh NAME [INNER] - a real first login inside the rig: new home from /etc/skel, then /usr/bin/startplasma-wayland
# (non-systemd boot path) with KWin on a virtual output. After the shell has settled, INNER runs in the session.
set -u
NAME=$1; INNER=${2:-/bin/true}; export HOME=/lab/homes/$NAME LOG=/lab/sessions/$NAME
[ "${KEEP:-0}" = 1 ] || rm -rf "$HOME"; mkdir -p "$LOG"
[ -d "$HOME" ] || { mkdir -p "$HOME"; cp -rT /etc/skel "$HOME"; [ -n "${SEED:-}" ] && "$SEED"; }
mkdir -p /tmp/bin; printf '#!/bin/sh\n[ -e /lab/bin/fake-udmabuf.so ] && export LD_PRELOAD=/lab/bin/fake-udmabuf.so\nexec /usr/bin/kwin_wayland_wrapper --virtual --width 1920 --height 1200 "$@"\n' > /tmp/bin/kwin_wayland_wrapper; chmod +x /tmp/bin/kwin_wayland_wrapper
export PATH=/tmp/bin:$PATH XDG_SESSION_TYPE=wayland LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe QT_FORCE_STDERR_LOGGING=1 INNER
export KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1
export QT_LOGGING_RULES='*.debug=false;qt.qpa.wayland.warning=false'; unset XDG_CONFIG_DIRS XDG_DATA_DIRS
cd "$HOME"
exec dbus-run-session -- /bin/bash -c ' exec 2>"$LOG/bus.log"
  /usr/bin/startplasma-wayland > "$LOG/startplasma.log" 2>&1 & SP=$!
  for i in $(seq 1 240); do qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 && break; sleep 0.25; done
  PS=$(pgrep -x plasmashell | head -1); [ -n "$PS" ] || { echo "no plasmashell"; tail -20 "$LOG/startplasma.log"; exit 1; }
  sleep ${SETTLE:-8}
  # take over the environment of the session
  while IFS= read -r -d "" kv; do case $kv in XDG_*|WAYLAND_DISPLAY=*|KDE_*|DISPLAY=*|QT_QPA*) export "$kv";; esac; done < /proc/$PS/environ
  export QT_QPA_PLATFORM=wayland; echo "XDG_CONFIG_DIRS=$XDG_CONFIG_DIRS"
  "$INNER"; RC=$?
  qdbus6 org.kde.Shutdown /Shutdown org.kde.Shutdown.logout >/dev/null 2>&1; for i in $(seq 1 40); do kill -0 $SP 2>/dev/null || break; sleep 0.25; done
  exit $RC'
