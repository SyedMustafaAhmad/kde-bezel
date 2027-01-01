#!/bin/bash
# scene-wallpaper-refresh.sh - the recommended refresh, guarded so that a picture the user chose is left alone (needs the "pair3" fixture: Global Themes with [Wallpaper] Image)
. /repo/visual/lib.sh; . /repo/visual/wpstate.sh
R='for (const d of desktops()) { if (d.wallpaperPlugin != "org.kde.image") continue; d.currentConfigGroup = ["Wallpaper","org.kde.image","General"]; if (String(d.readConfig("Image", "")) == "") { d.writeConfig("Image", "file:///x"); d.writeConfig("Image", ""); } }'
lnf() { plasma-apply-lookandfeel -a $1 2>/dev/null; sleep 5; }
settle 8; lnf org.example.vistest.dark; wp c1-applied
ps_eval 'for (const d of desktops()) { d.wallpaperPlugin="org.kde.color"; d.wallpaperPlugin="org.kde.image"; }'; sleep 4; wp c2-plugin-twice-in-one-script
ps_eval "$R"; sleep 4; wp c3-guarded-refresh
lnf org.kde.breezedark.desktop; ps_eval "$R"; sleep 4; wp c4-breezedark-guarded-refresh
plasma-apply-wallpaperimage ~/.local/share/wallpapers/VisTestWall >/dev/null; sleep 4; wp c5-user-picks-a-picture
ps_eval "$R"; sleep 4; wp c6-refresh-leaves-it-alone
