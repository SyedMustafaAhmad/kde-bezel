#!/bin/bash
# scene-wallpaper-live.sh - which action makes an unset wallpaper follow the theme? (D5)
. /repo/visual/lib.sh; . /repo/visual/wpstate.sh
tog() { ps_eval 'for (const d of desktops()) if (d.wallpaperPlugin=="org.kde.image") d.wallpaperPlugin="org.kde.color";'; sleep 0.3; ps_eval 'for (const d of desktops()) if (d.wallpaperPlugin=="org.kde.color") d.wallpaperPlugin="org.kde.image";'; sleep 4; }
img() { ps_eval 'for (const d of desktops()) { d.currentConfigGroup=["Wallpaper","org.kde.image","General"]; d.writeConfig("Image","'"$1"'"); }'; }
lnf() { plasma-apply-lookandfeel -a $1 2>/dev/null; sleep 5; }
restart() { local t0=$(date +%s%N); kquitapp6 plasmashell >/dev/null 2>&1; while pgrep -x plasmashell >/dev/null; do sleep 0.1; done; setsid plasmashell --no-respawn > "$RIG_LOG/plasmashell2.log" 2>&1 &
  sleep 1; until qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1; do sleep 0.2; done; sleep 8; }
settle 8; wp a0-start
lnf org.example.vistest.dark; wp a1-dark-applied; tog; wp a2-dark-plugin-toggled
lnf org.example.vistest.light; wp a3-light-applied; tog; wp a4-light-plugin-toggled
lnf org.example.vistest.dark; img file:///x; sleep 1; img ""; sleep 4; wp a5-dark-image-rewritten
lnf org.kde.breezedark.desktop; wp a6-breezedark-applied; tog; wp a7-breezedark-toggled
restart; wp a8-breezedark-restarted
lnf org.example.vistest.dark; restart; wp a9-dark-restarted
lnf org.example.vistest.light; wp b0-light-applied
lnf org.kde.breeze.desktop; tog; wp b1-breeze-toggled; restart; wp b2-breeze-restarted
