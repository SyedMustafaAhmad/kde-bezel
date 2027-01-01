#!/bin/bash
# First login on Kubuntu defaults, with the real startplasma-wayland (root-kubuntu chroot only), KWin inside Xvfb.
#   rig.sh /repo/plasma66/f6-firstlogin.sh NAME INNER_SCRIPT
# The chroot's kwin_wayland is wrapped once (by f6-prepare.sh) so that it opens at 1920x1200.
set -u
NAME=$1 INNER=$2; export HOME=/lab/homes/$NAME RIG_LOG=/lab/sessions/$NAME
if [ "${KEEP:-0}" != 1 ]; then rm -rf "$HOME"; cp -r /etc/skel "$HOME"; fi
mkdir -p "$RIG_LOG" /tmp/fb; cd "$HOME"
Xvfb :7 -screen 0 1920x1200x24 -fbdir /tmp/fb -nolisten tcp > /dev/null 2>&1 &
sleep 1
export RIG_INNER=$INNER
# the same chain as SDDM: login shell (profile files), then the session command on a private bus
exec env -u XDG_CONFIG_DIRS -u LC_ALL DISPLAY=:7 QT_FORCE_STDERR_LOGGING=1 LIBGL_ALWAYS_SOFTWARE=1 XDG_SESSION_TYPE=wayland bash --login -c '
  exec dbus-run-session -- bash -c "startplasma-wayland > $RIG_LOG/startplasma.log 2>&1 & sleep ${WAIT:-28}; $RIG_INNER"'
