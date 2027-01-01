#!/bin/bash
# e4b.sh - (host) undo with the minimal key list: fresh profile; customised profile with changes made WHILE the theme was active.
L=$(dirname "$(readlink -f "$0")"); B=$L/boot.sh; u() { $B user "$@"; }
SH=${BOOT_SHARE:-/tmp/claude-0/s/451550809136/scratchpad/booted/share}; D=org.example.booted.dark; Li=org.example.booted.light
relog() { $B logout >/dev/null; $B login >/dev/null; sleep 9; }
save() { u bash -c "mkdir -p $OI/$1 && cp -a ~/.config $OI/$1/config && mkdir -p $OI/$1/share && cd ~/.local/share && cp -a \$(ls -A | grep -v -E '^(baloo|kactivitymanagerd|Trash)\$') $OI/$1/share/"; }
for K in ${CASES:-fresh later-tweaks later-scheme no-session}; do
  O=$SH/e4b-$K-$(date +%H%M%S); mkdir -p $O; chmod 777 $O; OI=/lab/${O##*/}
  echo; echo "######## $K"; $B newhome; $B login; sleep 10
  [ $K = fresh ] || { u /repo/booted/customise.sh >/dev/null; sleep 2; }
  relog; relog; save base; u /repo/booted/baseline.sh record /home/lab/.local/state/bootedtest/baseline
  u env TUNED=1 /repo/booted/install-follow.sh >/dev/null 2>&1
  u kwriteconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel --notify $Li; u kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel --notify $D
  u kcmdrive apply $D >/dev/null; sleep 3; relog; u kcmdrive apply $Li >/dev/null; sleep 3
  case $K in
  later-tweaks) echo "-- later changes by the user: cursor theme, font size 12, second panel height 50"
    u bash -c 'kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme --notify stubcursors; kwriteconfig6 --file kdeglobals --group General --key font --notify -- "Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"; busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "panels()[1].height=50"' >/dev/null;;
  later-scheme) echo "-- later change by the user: colour scheme BreezeDark"; u plasma-apply-colorscheme BreezeDark >/dev/null;;
  no-session) echo "-- undo while logged out (no display, no plasmashell)"; $B logout >/dev/null;;
  esac; sleep 2
  u systemctl --user disable --now bootedtest-follow.path bootedtest-follow.service 2>/dev/null
  u env TAG=off /home/lab/.local/share/bootedtest/sync off; u /repo/booted/baseline.sh undo /home/lab/.local/state/bootedtest/baseline; sleep 3; save undone
  echo "== after the undo, same session"; python3 $L/difftree.py $O/base $O/undone > $O/d; grep -v 'ONLY AFTER .*\(booted\|Booted\)' $O/d; echo "   (of these $(grep -c 'ONLY AFTER .*\(booted\|Booted\)' $O/d) are the installed files)"
  relog; save relogin; echo "== after one more login"; python3 $L/difftree.py $O/base $O/relogin | grep -v 'ONLY AFTER .*\(booted\|Booted\)'
done
