#!/bin/bash
# prepare-root.sh ROOT - one-time changes to a private copy of the Arch rig so that it boots to a lingering user session.
set -eu
R=${1:?root}; [ -e "$R/usr/bin/startplasma-wayland" ]
mkdir -p "$R/var/lib/systemd/linger"; touch "$R/var/lib/systemd/linger/lab"
chroot "$R" /bin/bash -c '
  systemd-machine-id-setup
  for u in systemd-networkd systemd-networkd-wait-online systemd-resolved systemd-timesyncd plasmalogin sddm NetworkManager bluetooth; do systemctl disable $u 2>/dev/null || true; done
  systemctl set-default multi-user.target
  systemctl mask systemd-firstboot systemd-udevd systemd-udev-trigger systemd-homed systemd-userdbd.socket systemd-networkd systemd-resolved console-getty getty@tty1'
install -d -o 1000 -g 1000 "$R/home/lab"
# headless KWin: same wrapper as the stock unit, virtual output instead of DRM
D=$R/etc/systemd/user/plasma-kwin_wayland.service.d; mkdir -p "$D"
printf '[Service]\nExecStart=\nExecStart=/usr/bin/kwin_wayland_wrapper --xwayland --virtual --width 1920 --height 1200\n' > "$D/10-virtual.conf"
# PowerDevil waits for hardware services that do not exist here (up to 90 s), which keeps plasma-workspace.target in "starting"; mask it in the rig.
ln -sf /dev/null "$R/etc/systemd/user/plasma-powerdevil.service"
# Compositing without a GPU: the visual rig's preload shim (needs gcc in the root; the file capability would disable LD_PRELOAD).
# Without it KWin never sends frame callbacks and plasmashell creates no panel views after a login.
if [ -x "$R/usr/bin/gcc" ]; then
  cp "$(dirname "$(readlink -f "$0")")/../visual/fake-udmabuf.c" "$R/usr/local/src/"
  chroot "$R" /bin/bash -c 'gcc -shared -fPIC -O2 -o /usr/local/lib/fake-udmabuf.so /usr/local/src/fake-udmabuf.c -ldl; setcap -r /usr/bin/kwin_wayland || true'
  printf '[Service]\nEnvironment=LD_PRELOAD=/usr/local/lib/fake-udmabuf.so\n' > "$D/20-shim.conf"
fi
printf '[Daemon]\nAutolock=false\nLockOnResume=false\n' > "$R/etc/xdg/kscreenlockerrc"   # otherwise the session locks after five idle minutes
