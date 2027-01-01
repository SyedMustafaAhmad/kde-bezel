#!/bin/bash
# 00-build-rig.sh - build the throwaway Arch Linux + Plasma chroot used for the Bezel lab notes.
# Host requirements: root, Linux with mount/PID namespaces (unshare), curl, tar, zstd. About 4 GB of disk.
# Nothing is installed on the host; everything lives under $LAB. Re-running is safe (steps are skipped when done).
#
#   LAB=/some/scratch/dir ./00-build-rig.sh
#
# Proxy/TLS: if the host reaches the internet through a TLS-intercepting proxy, export HTTPS_PROXY and set
# EXTRA_CA=/path/to/proxy-ca.crt; the CA is added to the chroot trust store (TLS verification stays on).
set -euo pipefail
LAB=${LAB:?set LAB to a scratch directory}
MIRROR=${MIRROR:-https://geo.mirror.pkgbuild.com}
HERE=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
RIG="$HERE/rig.sh"
R="$LAB/root.x86_64"
mkdir -p "$LAB/dl-bootstrap" "$LAB/share"

if [ ! -d "$R/usr" ]; then
  cd "$LAB/dl-bootstrap"
  curl -fsS -o sha256sums.txt "$MIRROR/iso/latest/sha256sums.txt"
  curl -fsS -o archlinux-bootstrap-x86_64.tar.zst "$MIRROR/iso/latest/archlinux-bootstrap-x86_64.tar.zst"
  sha256sum -c --ignore-missing sha256sums.txt          # must print: archlinux-bootstrap-x86_64.tar.zst: OK
  tar --zstd -xf archlinux-bootstrap-x86_64.tar.zst --numeric-owner -C "$LAB"
fi

printf 'Server = %s/$repo/os/$arch\n' "$MIRROR" > "$R/etc/pacman.d/mirrorlist"
sed -i 's/^ParallelDownloads = .*/ParallelDownloads = 3/' "$R/etc/pacman.conf"
if [ -n "${EXTRA_CA:-}" ]; then cp "$EXTRA_CA" "$R/etc/ca-certificates/trust-source/anchors/extra-ca.crt"; fi

export LAB
"$RIG" --root /bin/bash -c '
  set -e
  update-ca-trust
  [ -d /etc/pacman.d/gnupg/private-keys-v1.d ] || { pacman-key --init; pacman-key --populate archlinux; }
  id lab >/dev/null 2>&1 || useradd -m -u 1000 -s /bin/bash lab
'
PKGS="plasma-workspace plasma-desktop kwin breeze breeze-gtk kde-gtk-config kpackage kconfig kde-cli-tools plasma-sdk aurorae
      sddm sddm-kcm kscreen konsole qt6-tools xorg-xwayland dbus plasma-login-manager spectacle union knighttime plasma-integration
      ocean-sound-theme breeze-plymouth plymouth-kcm qqc2-breeze-style noto-fonts ttf-hack wayland-utils strace imagemagick python
      diffutils less labwc grim wlr-randr"
# The mirror sometimes stalls behind a proxy: retry, and never let pacman give up on slow downloads.
for attempt in 1 2 3 4 5; do
  if "$RIG" --root pacman -Syu --noconfirm --needed --disable-download-timeout $PKGS; then break; fi
  echo "pacman attempt $attempt failed; retrying" >&2; sleep 5
done
mkdir -p "$LAB/share/homes" "$LAB/share/sessions" "$LAB/share/shots"
chown -R 1000:1000 "$LAB/share"
"$RIG" /bin/bash -c 'pacman -Q plasma-workspace kwin libplasma kpackage qt6-base; /repo/testpkgs/make-test-wallpapers.sh /lab/wp > /dev/null && echo "test wallpapers generated in /lab/wp"'
echo "Rig ready. Examples:"
echo "  $RIG /repo/e1/collect-e1.sh"
echo "  $RIG /repo/e2/run-e2.sh kpackagetool"
echo "  $RIG /usr/bin/env FRESH=1 KDED=1 PRE=/repo/e3/pre-install.sh /repo/rig/session.sh e3-fw13 2256x1504@1.5 /repo/e3/run-e3.sh fw13 full"
