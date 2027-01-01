#!/bin/bash
# rig.sh dbus-run-session -- /repo/plasma66/default-live.sh     asks happen at 0.5, 4.5, 8.5, 12.5, 16.5 s
. /repo/v2/lib.sh
QML=$(command -v qml6 || echo /usr/lib/qt6/bin/qml); plasmashell --version 2>/dev/null
run() { # label lnf-wallpaper(yes/no)
  fresh f2l; cp -r /lab/f66/. "$XDG_DATA_HOME/"; ln -s wallpapers/F66Wall "$XDG_DATA_HOME/F66Wall"
  [ "$2" = yes ] && for v in dark light; do printf '\n[Wallpaper]\nImage=F66User\n' >> "$XDG_DATA_HOME/plasma/look-and-feel/org.example.f66.$v/contents/defaults"; done
  q plasma-apply-lookandfeel -a $3 >/dev/null
  echo "== $1"; "$QML" /repo/plasma66/default-live.qml > "$HOME/out.txt" 2>&1 & Q=$!
  sleep 2; q plasma-apply-lookandfeel -a $4 >/dev/null; sleep 4; q plasma-apply-lookandfeel -a $5 >/dev/null; wait $Q
  grep -o 'ask .*' "$HOME/out.txt" | sed "s#file://$XDG_DATA_HOME#~/.local/share#" | sed -n '1p;2p;5p' | paste -sd'|' ; }
B=org.kde.breeze.desktop D=org.example.f66.dark L=org.example.f66.light
run "style only: start Breeze, switch to test dark, then light" no $B $D $L
run "style only: start test dark, switch to Breeze, then test light" no $D $B $L
run "Global Theme names F66User: start Breeze, dark, light" yes $B $D $L
