#!/bin/bash
cd "$(dirname "$0")"; L() { timeout 110 nice -n 10 ./vrig.sh "$@" 2>/dev/null | grep -v SpiReg; }
for v in arch fedora45 bazzite aurora cachyos opensuse debian; do L $v /repo/vendor/firstlogin.sh pr-$v /repo/vendor/probes.sh > results/probes-$v.txt; done
for v in bazzite aurora fedora45; do L $v /repo/vendor/firstlogin.sh ew-$v /repo/vendor/explicit-wallpaper.sh > results/explicit-$v.txt; done
L fedora45 /repo/vendor/firstlogin.sh br /repo/vendor/breeze-on-vendor.sh > results/breeze-on-fedora.txt; L fedora45 /usr/bin/env KEEP=1 /repo/vendor/firstlogin.sh br /repo/vendor/relogin-check.sh >> results/breeze-on-fedora.txt
echo done
