#!/bin/bash
# boot.sh - run a root file system with systemd as PID 1 in throwaway namespaces (no systemd-nspawn needed).
#   boot.sh start            boot it; returns when the system is running
#   boot.sh root CMD...      run CMD as root inside
#   boot.sh user CMD...      run CMD as user "lab" inside with the environment of the user's systemd manager
#   boot.sh stop             shut it down and report what is left
# BOOT_ROOT = a private, writable copy of the Arch rig; BOOT_SHARE = scratch, visible as /lab; this folder's parent is /repo (ro).
# Works on a host whose own init is not systemd and whose cgroup layout is v1 or hybrid.
# The script deletes nothing. After "stop" an empty cgroup directory "bezel-booted" stays in the host's cgroup2 tree (rmdir it).
set -euo pipefail
W=${BOOT_WORK:-/tmp/claude-0/s/451550809136/scratchpad/booted}
R=${BOOT_ROOT:-$W/root}; SHARE=${BOOT_SHARE:-$W/share}; PIDF=$W/init.pid
REPO=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
CG2=$(awk '$3=="cgroup2"{print $2; exit}' /proc/mounts)
enter() { nsenter -t "$(cat "$PIDF")" --all --root --wd=/ "$@"; }
case ${1:?start|root|user|stop} in
start)
  mkdir -p "$SHARE" "$CG2/bezel-booted"; export R SHARE REPO
  # own cgroup first, then a cgroup namespace: systemd sees only this subtree and cannot touch the host's cgroups
  setsid bash -c 'echo $$ > "$0/bezel-booted/cgroup.procs"; exec nice -n 5 unshare --mount --pid --uts --ipc --cgroup --net --fork --kill-child -- /bin/bash -c "$1"' "$CG2" '
    set -e
    mount --make-rprivate /
    mount --bind "$R" "$R"; cd "$R"
    mount -t proc proc proc; mount --bind proc/sys proc/sys; mount -o remount,bind,ro proc/sys
    mount --bind /dev/null proc/sysrq-trigger
    mount -t sysfs -o ro sysfs sys
    mount -t cgroup2 cgroup2 sys/fs/cgroup
    mount -t tmpfs -o mode=755 tmpfs dev
    for n in null zero full random urandom tty; do touch dev/$n; mount --bind /dev/$n dev/$n; done
    mkdir dev/pts dev/shm; mount -t devpts -o newinstance,ptmxmode=0666,mode=620,gid=5 devpts dev/pts; ln -s pts/ptmx dev/ptmx
    ln -s /proc/self/fd dev/fd; ln -s fd/0 dev/stdin; ln -s fd/1 dev/stdout; ln -s fd/2 dev/stderr
    mount -t tmpfs -o mode=1777 tmpfs dev/shm; mount -t tmpfs -o mode=755 tmpfs run; mount -t tmpfs -o mode=1777 tmpfs tmp
    mkdir -p lab repo; mount --bind "$SHARE" lab; mount --bind "$REPO" repo; mount -o remount,bind,ro repo
    ip link set lo up 2>/dev/null || true
    hostname booted
    pivot_root . .; umount -l .; cd /
    exec env -i container=other PATH=/usr/bin setpriv --bounding-set -sys_time,-sys_module,-sys_rawio,-syslog /usr/lib/systemd/systemd --log-target=journal
  ' > "$W/boot.log" 2>&1 < /dev/null &
  for i in $(seq 1 100); do
    sleep 0.3
    up=$(pgrep -f '^unshare --mount --pid --uts --ipc --cgroup --net' | head -1) || continue
    p=$(pgrep -P "$up" | head -1) || continue
    echo "$p" > "$PIDF"
    s=$(enter /usr/bin/systemctl is-system-running 2>/dev/null) || true
    case $s in running|degraded) echo "booted: $s (init pid $p)"; exit 0;; esac
  done
  echo "boot did not finish"; tail "$W/boot.log"; exit 1;;
root) shift; enter /usr/bin/env -i PATH=/usr/bin HOME=/root TERM=dumb LANG=C.UTF-8 "$@";;
user) shift   # the user manager environment carries WAYLAND_DISPLAY, XDG_CONFIG_DIRS etc. once Plasma runs
  enter /usr/bin/env -i PATH=/usr/bin /usr/bin/setpriv --reuid 1000 --regid 1000 --init-groups -- /bin/bash -c '
    export HOME=/home/lab USER=lab LOGNAME=lab XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
    set -a; eval "$(systemctl --user show-environment 2>/dev/null)"; set +a; cd "$HOME"; exec "$@"' user "$@";;
stop)
  [ -s "$PIDF" ] || exit 0; p=$(cat "$PIDF")
  if [ -d "/proc/$p" ]; then enter /usr/bin/systemctl poweroff >/dev/null 2>&1 || true; for i in $(seq 1 60); do [ -d "/proc/$p" ] || break; sleep 0.5; done; fi
  if [ -d "/proc/$p" ]; then kill -9 "$p"; sleep 0.5; fi
  : > "$PIDF"
  echo "stopped; processes left in the cgroup: $(cat "$CG2"/bezel-booted/cgroup.procs | wc -l); mounts left: $(grep -c "$R" /proc/mounts || true)";;
esac
