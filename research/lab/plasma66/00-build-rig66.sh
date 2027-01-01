#!/bin/bash
# 00-build-rig66.sh - build a throwaway Ubuntu 26.04 "resolute" chroot with Plasma 6.6 (run as root on a Debian/Ubuntu host).
#   LAB66=/some/scratch/dir [EXTRA_CA=/path/to/ca-bundle.crt] [HTTPS_PROXY=...] ./00-build-rig66.sh
# Everything lives in $LAB66 (about 3 GB). Use ../rig/rig.sh with LAB, RIG_ROOT and RIG_SHARE to enter it (see env.sh).
set -euo pipefail
LAB66=${LAB66:?set LAB66 to a scratch directory}
HERE=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
MIRROR=${MIRROR:-https://archive.ubuntu.com/ubuntu}
R=$LAB66/root
KEYRING=/usr/share/keyrings/ubuntu-archive-keyring.gpg
command -v debootstrap >/dev/null || apt-get install -y debootstrap
# debootstrap only needs a script of that name; every Ubuntu release uses the same one
[ -e /usr/share/debootstrap/scripts/resolute ] || { mkdir -p "$LAB66/dbs"; cp -a /usr/share/debootstrap/. "$LAB66/dbs/"; ln -sf gutsy "$LAB66/dbs/scripts/resolute"; export DEBOOTSTRAP_DIR=$LAB66/dbs; }
if [ ! -e "$R/.base-done" ]; then
  debootstrap --variant=minbase --arch=amd64 --keyring="$KEYRING" --components=main,universe \
    --include=ca-certificates,gpgv resolute "$R" "$MIRROR"
  touch "$R/.base-done"
fi
cat > "$R/etc/apt/sources.list" <<S
deb [signed-by=$KEYRING] $MIRROR resolute main restricted universe
deb [signed-by=$KEYRING] $MIRROR resolute-updates main restricted universe
deb [signed-by=$KEYRING] $MIRROR resolute-security main restricted universe
S
rm -f "$R"/etc/apt/sources.list.d/*
[ -n "${EXTRA_CA:-}" ] && { cp "$EXTRA_CA" "$R/etc/ssl/extra-ca.crt"; echo 'Acquire::https::CaInfo "/etc/ssl/extra-ca.crt";' > "$R/etc/apt/apt.conf.d/90ca"; }
printf 'APT::Install-Recommends "false";\nAcquire::Retries "5";\n' > "$R/etc/apt/apt.conf.d/91lab"
printf '#!/bin/sh\nexit 101\n' > "$R/usr/sbin/policy-rc.d"; chmod +x "$R/usr/sbin/policy-rc.d"
export LAB=$LAB66 RIG_ROOT=$R RIG_SHARE=$LAB66/share
RIG=$HERE/../rig/rig.sh
AS_ROOT="/usr/bin/env PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin DEBIAN_FRONTEND=noninteractive"
"$RIG" --root $AS_ROOT /bin/bash -c 'set -e; apt-get update; apt-get -y dist-upgrade; id lab >/dev/null 2>&1 || useradd -m -u 1000 -s /bin/bash lab'
PKGS="plasma-workspace plasma-desktop kwin-wayland kwin-style-breeze kde-style-breeze breeze-icon-theme breeze-gtk-theme breeze-cursor-theme
      kpackagetool6 libkf6config-bin kde-config-gtk-style powerdevil kscreen qdbus-qt6 qml-qt6 dbus dbus-user-session dbus-bin
      python3 python3-gi systemsettings inotify-tools imagemagick strace xvfb konsole fonts-noto-core libgl1-mesa-dri procps"
"$RIG" --root $AS_ROOT /bin/bash -c "set -e; apt-get install -y ${EXTRA_PKGS:-} $(echo $PKGS)"
chown 1000:1000 "$LAB66/share"
"$RIG" /bin/bash -c 'dpkg-query -W -f "\${Package} \${Version}\n" plasma-workspace plasma-desktop kwin-wayland libkf6configcore6 libqt6core6t64'
