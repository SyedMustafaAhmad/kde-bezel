#!/bin/bash
# scene-tour.sh - the shell surfaces one after the other. Sizes are worked out from the logical screen size.
. /repo/visual/lib.sh
W=$(awk "BEGIN{print int($RIG_W/$RIG_SCALE)}"); H=$(awk "BEGIN{print int($RIG_H/$RIG_SCALE)}")
settle 10
ps_eval 'desktops()[0].addWidget("org.kde.plasma.analogclock", 40, 40, 260, 260); desktops()[0].addWidget("org.kde.plasma.calendar", 40, 330, 260, 320);' ; sleep 3
shot 01-desktop
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.activateLauncherMenu; sleep 3; shot 02-launcher
fi_ key esc; sleep 1
fi_ move $((W-90)) $((H-30)) click sleep 300 move $((W-500)) 300; sleep 3; shot 03-calendar
fi_ key esc; sleep 1
fi_ move $((W/2)) $((H/3)) rclick; sleep 2; fi_ move $((W/2+40)) $((H/3+80)); sleep 1; shot 04-contextmenu
fi_ key esc key esc; sleep 1
notify-send -a "Test app" -i dialog-information "Notification title" "Body text of a test notification with some words in it." ; sleep 2
qdbus6 org.kde.plasmashell /org/kde/osdService org.kde.osdService.brightnessChanged 60 >/dev/null 2>&1; sleep 1; shot 05-notification-osd
sleep 3
fi_ move 85 $((H-30)) sleep 100 move 86 $((H-28)); sleep 3; shot 06-tooltip
fi_ move $((W/2)) $((H/2))
