#!/bin/bash
# scene-style.sh - close-ups (native pixels) of every surface that a Plasma Style draws. Output: full shots + crops.
. /repo/visual/lib.sh
L() { awk "BEGIN{print int(($1)/$RIG_SCALE)}"; }; P() { awk "BEGIN{print int(($1)*$RIG_SCALE)}"; }
W=$(L $RIG_W); H=$(L $RIG_H)
crop() { magick "$OUT/$1.png" -crop "$(P $3)x$(P $4)+$(P $5)+$(P $6)" +repage "$OUT/$2.png"; }   # SRC DST w h x y, logical
panel() { ps_eval "for (const p of panels()) { $1 }"; sleep 3; }
settle 8
notify-send -t 60000 -a "Test app" -i dialog-information "Notification title" "Body text of a test notification." ; sleep 2
qdbus6 org.kde.plasmashell /org/kde/osdService org.kde.osdService.brightnessChanged 60 >/dev/null 2>&1; sleep 1; shot full-osd
crop full-osd osd 300 70 $((W/2-150)) $((H*3/5)); crop full-osd notif 360 160 $((W-360)) $((H-210))
crop full-osd panel-L 240 60 0 $((H-60)); crop full-osd panel-R 240 60 $((W-240)) $((H-60))
fi_ move $((W-20)) $((H-140)); sleep 0.5
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.activateLauncherMenu; sleep 3; fi_ move 120 $((H-400)); sleep 1; shot full-launcher
crop full-launcher launcher 700 600 0 $((H-600)); fi_ key esc; sleep 1
fi_ move $((W-90)) $((H-25)) click sleep 300 move $((W-400)) 200; sleep 3; shot full-calendar; crop full-calendar calendar 620 560 $((W-620)) $((H-560)); fi_ key esc; sleep 1
fi_ move 85 $((H-25)) sleep 100 move 86 $((H-23)); sleep 3; shot full-tooltip; crop full-tooltip tooltip 330 140 0 $((H-140)); fi_ move $((W/2)) $((H/4)); sleep 1
fi_ rclick sleep 1200 move $((W/2+30)) $((H/4+60)); sleep 1; shot full-menu; crop full-menu menu 260 200 $((W/2-10)) $((H/4-10)); fi_ key esc; sleep 1
ps_eval 'desktops()[0].addWidget("org.kde.plasma.calendar", 40, 40, 300, 280); desktops()[0].addWidget("org.kde.plasma.systemmonitor.cpu", 380, 40, 200, 200);' ; sleep 4; shot full-widget; crop full-widget widget 640 340 0 0
if [ "${PANELS:-1}" = 1 ]; then
  for o in opaque translucent adaptive; do panel "p.opacity='$o'"; shot tmp; crop tmp panel-$o-floating 240 60 0 $((H-60)); panel "p.floating=false"; shot tmp; crop tmp panel-$o-docked 240 60 0 $((H-60)); panel "p.floating=true"; done
  qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect blur; sleep 2; shot tmp; crop tmp panel-noblur 240 60 0 $((H-60)); crop tmp widget-noblur 640 340 0 0
fi
rm -f "$OUT/tmp.png"
