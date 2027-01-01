#!/bin/bash
# rig.sh - run a command inside the Arch/Plasma chroot rig, in throwaway mount + PID namespaces.
#
#   rig.sh [--root] CMD [ARGS...]      run CMD as user "lab" (uid 1000), or as root with --root
#
# Everything mounted here disappears when the command exits, and every process started inside is
# killed with it (PID namespace + --kill-child), so nothing can leak onto the host.
# Host side:  $LAB/root.x86_64  = the chroot;  $LAB/share = persistent scratch, visible as /lab inside;
#             the repository's research/lab folder is visible read-only as /repo inside.
set -euo pipefail
LAB=${LAB:-/tmp/claude-0/s/451550809136/scratchpad/lab}
ROOT=${RIG_ROOT:-$LAB/root.x86_64}
SHARE=${RIG_SHARE:-$LAB/share}
REPO=${RIG_REPO:-$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)}
AS=lab
if [ "${1:-}" = "--root" ]; then AS=root; shift; fi
[ $# -ge 1 ] || { echo "usage: rig.sh [--root] CMD [ARGS...]" >&2; exit 2; }
mkdir -p "$SHARE"
export RIG_ROOT_="$ROOT" RIG_SHARE_="$SHARE" RIG_REPO_="$REPO" RIG_AS_="$AS"
exec unshare --mount --pid --fork --kill-child -- /bin/bash -c '
  set -e
  R=$RIG_ROOT_
  mount --bind "$R" "$R"
  mount -t proc proc "$R/proc"
  mount --rbind /sys "$R/sys"
  mount --rbind /dev "$R/dev"
  mount -t tmpfs -o mode=1777 tmpfs "$R/dev/shm"
  mount -t tmpfs -o mode=1777 tmpfs "$R/tmp"
  mount -t tmpfs -o mode=755 tmpfs "$R/run"
  mkdir -p "$R/lab" "$R/repo"
  mount --bind "$RIG_SHARE_" "$R/lab"
  mount --bind -o ro "$RIG_REPO_" "$R/repo" && mount -o remount,bind,ro "$R/repo"
  mkdir -p "$R/run/user/0" "$R/run/user/1000" "$R/run/dbus"
  chmod 700 "$R/run/user/0" "$R/run/user/1000"
  chown 1000:1000 "$R/run/user/1000" 2>/dev/null || true
  PROXY=${HTTPS_PROXY:-${https_proxy:-}}
  COMMON="PATH=/usr/local/sbin:/usr/local/bin:/usr/bin TERM=${TERM:-xterm} LANG=C.UTF-8 LC_ALL=C.UTF-8 https_proxy=$PROXY HTTPS_PROXY=$PROXY no_proxy=localhost,127.0.0.1"
  if [ "$RIG_AS_" = root ]; then
    exec chroot "$R" /usr/bin/env -i $COMMON HOME=/root USER=root LOGNAME=root XDG_RUNTIME_DIR=/run/user/0 "$@"
  else
    exec chroot "$R" /usr/bin/env -i $COMMON HOME=/home/lab USER=lab LOGNAME=lab XDG_RUNTIME_DIR=/run/user/1000 \
      /usr/bin/setpriv --reuid 1000 --regid 1000 --init-groups -- "$@"
  fi
' rig "$@"
