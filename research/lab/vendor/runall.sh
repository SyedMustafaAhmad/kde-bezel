#!/bin/bash
# runall.sh - regenerate results/ (about 12 minutes)
cd "$(dirname "$0")"; SH=${VR_SHARE:-/tmp/claude-0/s/451550809136/scratchpad/rig-vendor/share}; L() { timeout 170 nice -n 10 ./vrig.sh "$@" 2>/dev/null | grep -v SpiReg; }
for v in arch fedora45 bazzite aurora cachyos opensuse debian; do
  L $v /repo/vendor/firstlogin.sh $v /repo/vendor/panels.sh > results/first-$v.txt; ./snap.sh $SH/homes/$v | sed "s|/lab/homes/$v|~|g" >> results/first-$v.txt
  L $v /usr/bin/env NAME_V=$v KEEP=1 /repo/vendor/firstlogin.sh $v /repo/vendor/switch.sh > results/switch-$v.txt; done
./run-setup.sh; ./runall-tests.sh
for v in bazzite aurora fedora45; do L $v /repo/vendor/firstlogin.sh ew-$v /repo/vendor/explicit-wallpaper.sh > results/explicit-$v.txt; done
L fedora45 /repo/vendor/firstlogin.sh br /repo/vendor/breeze-on-vendor.sh > results/breeze-on-fedora.txt; L fedora45 /usr/bin/env KEEP=1 /repo/vendor/firstlogin.sh br /repo/vendor/relogin-check.sh >> results/breeze-on-fedora.txt
for v in gr-vendor debian; do echo "## $v"; L $v /repo/vendor/firstlogin.sh lk-$v /repo/vendor/lockscreen.sh; done > results/lockscreen.txt
for v in fedora45 bazzite cachyos opensuse debian arch; do echo "## $v"; L $v /repo/vendor/firstlogin.sh id-$v /repo/vendor/ids.sh; done > results/ids.txt
L arch /repo/vendor/greeter-prep.sh >/dev/null; for c in vendor kcmsync admin dropin noimage bazzite aurora cachyos; do echo "== $c"; L gr-$c /repo/vendor/greeter.sh $c; done > results/greeter.txt
L gr-vendor --root /repo/vendor/login-proto-test.sh > results/login-proto.txt
