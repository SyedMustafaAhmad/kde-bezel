#!/bin/bash
# re-run of the vendor tests on every system, plus an old CachyOS account
cd "$(dirname "$0")"; L() { timeout 110 nice -n 10 ./vrig.sh "$@" 2>/dev/null | grep -v SpiReg; }
for v in arch fedora45 bazzite aurora cachyos opensuse debian; do L $v /repo/vendor/firstlogin.sh pr-$v /repo/vendor/probes.sh > results/probes-$v.txt; done
L cachyos /usr/bin/env SEED=/repo/vendor/seed-cachyos-old.sh /repo/vendor/firstlogin.sh pr-cachyos-old /repo/vendor/probes.sh > results/probes-cachyos-old-account.txt
