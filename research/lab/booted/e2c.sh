#!/bin/bash
# e2c.sh - several sync runs at the same time (service plus a manual "bezel sync"), with and without the lock.
ST=~/.local/state/bootedtest; D=org.example.booted.dark; B=org.kde.breeze.desktop; PKG=~/.config/kdedefaults/package; S=~/.local/share/bootedtest/sync
h() { busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "print(panels()[0].height)"; }
bad() { [ "$(h)" = 's "46"' ] && ! grep -qs AnimationDurationFactor ~/.config/kdeglobals && ! grep -qsE 'ShadowStrength|TitleAlignment' ~/.config/breezerc; }
systemctl --user stop bootedtest-follow.path
plasma-apply-lookandfeel -a $B >/dev/null 2>&1; TAG=man $S; echo "start: panel $(h)"
for mode in locked unlocked; do
  [ $mode = unlocked ] && export NOLOCK=1 || unset NOLOCK
  wrong=0
  for r in $(seq 1 15); do
    printf %s $D > $PKG; for i in 1 2 3 4; do TAG=c$i $S & sleep 0.0$((RANDOM%9)); done; wait
    printf %s $B > $PKG; for i in 1 2 3 4; do TAG=c$i $S & sleep 0.0$((RANDOM%9)); done; wait
    bad || { wrong=$((wrong+1)); [ $wrong = 1 ] && echo "  first wrong result ($mode, round $r): panel $(h), $(grep -s Anim ~/.config/kdeglobals) $(grep -sE 'Shadow|Title' ~/.config/breezerc | paste -sd' '), ledger: $(grep -H . $ST/extras/* | sed 's#.*/##' | paste -sd' ')"
      busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "panels()[0].height=46" >/dev/null; for f in $ST/extras/*; do : > $f; done
      kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --delete ''; kwriteconfig6 --file breezerc --group Common --key ShadowStrength --delete ''; kwriteconfig6 --file breezerc --group Windeco --key TitleAlignment --delete ''; }
  done
  echo "$mode: on+off with 4 parallel runs each, 15 rounds, not clean afterwards: $wrong"
done
systemctl --user start bootedtest-follow.path
