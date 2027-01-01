#!/bin/bash
# run-setup.sh - first login of an account created by plasma-setup on Fedora, for the three ways the switch can be left
cd "$(dirname "$0")"; SH=${VR_SHARE:-/tmp/claude-0/s/451550809136/scratchpad/rig-vendor/share}
for c in untouched dark toggle; do s=/repo/vendor/setup-$c.sh; [ $c = untouched ] && s=/bin/true
  timeout 100 nice -n 10 ./vrig.sh fedora45 /repo/vendor/firstlogin.sh psetup-$c $s >/dev/null 2>&1
  timeout 100 nice -n 10 ./vrig.sh fedora45 /usr/bin/env SEED=/repo/vendor/seed-setup.sh SETUP_HOME=psetup-$c /repo/vendor/firstlogin.sh fedora45-$c /repo/vendor/panels.sh 2>/dev/null > results/first-fedora45-setup-$c.txt
  ./snap.sh $SH/homes/fedora45-$c | sed "s|/lab/homes/fedora45-$c|~|g" >> results/first-fedora45-setup-$c.txt; done
