#!/bin/bash
# scene-rank.sh - surfaces that show the small widget files: tasks, launcher, tray popup, calendar, KRunner, notification with buttons, control gallery
. /repo/visual/lib.sh
L() { awk "BEGIN{print int(($1)/$RIG_SCALE)}"; }; P() { awk "BEGIN{print int(($1)*$RIG_SCALE)}"; }
W=$(L $RIG_W); H=$(L $RIG_H)
crop() { magick "$OUT/tmp.png" -crop "$(P $2)x$(P $3)+$(P $4)+$(P $5)" +repage "$OUT/$1.png"; }
settle 7
app gal qml6 /repo/visual/gallery.qml; app dolphin dolphin; app konsole konsole; sleep 7
win_place dolphin 20 20 500 300; win_place konsole 560 20 400 300; win_activate dolphin; sleep 1
fi_ move 205 $((H-25)); sleep 0.6; fi_ move 207 $((H-26)); sleep 0.7; shot tmp; crop tasks 420 60 0 $((H-60)); fi_ move $((W-30)) 30
win_close dolphin; win_close konsole; sleep 1; win_place qml 20 20 760 520; sleep 1; shot tmp; crop gallery 800 560 0 0
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.activateLauncherMenu; sleep 3; fi_ move 120 $((H-370)) ; sleep .5; fi_ move 122 $((H-372)) click; sleep 1.5; fi_ move 400 $((H-420)) move 402 $((H-422)); sleep .5; shot tmp; crop launcher 690 580 0 $((H-580)); fi_ key esc; sleep 1
fi_ move $((W-135)) $((H-25)) click; sleep 3; fi_ move $((W-200)) $((H-250)); sleep 1; shot tmp; crop tray 560 560 $((W-560)) $((H-560)); fi_ key esc; sleep 1
fi_ move $((W-90)) $((H-25)) click sleep 2500 move $((W-300)) $((H-200)) move $((W-302)) $((H-201)); sleep 1; shot tmp; crop calendar 620 540 $((W-620)) $((H-540)); fi_ key esc; sleep 1
timeout 20 notify-send -t 15000 -A yes=Accept -A no=Decline -a "Test app" "Notification title" "Body text" >/dev/null & sleep 3; shot tmp; crop notif 360 200 $((W-360)) $((H-250))
win_close qml; krunner >/dev/null 2>&1 & sleep 4; qdbus6 org.kde.krunner /App org.kde.krunner.App.query sys >/dev/null 2>&1; sleep 4; shot tmp; crop krunner 700 400 $((W/2-350)) 0; pkill krunner
rm -f "$OUT/tmp.png"
