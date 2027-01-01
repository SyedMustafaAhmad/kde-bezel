#!/bin/bash
# scene-windows.sh - Dolphin, Konsole and System Settings on the desktop, placed relative to the logical screen size.
. /repo/visual/lib.sh
W=$(awk "BEGIN{print int($RIG_W/$RIG_SCALE)}"); H=$(awk "BEGIN{print int($RIG_H/$RIG_SCALE)}")
mkdir -p ~/Documents ~/Downloads ~/Music ~/Pictures ~/Videos ~/Desktop; rmdir ~/Desktop; echo hello > ~/notes.txt
settle 8
app dolphin dolphin --new-window "$HOME"; app konsole konsole; app ss systemsettings ${KCM:-kcm_colors}
sleep 12
win_place dolphin $((W*3/100)) $((H*4/100)) $((W*50/100)) $((H*52/100))
win_place systemsettings $((W*38/100)) $((H*28/100)) $((W*58/100)) $((H*62/100))
win_place konsole $((W*6/100)) $((H*52/100)) $((W*38/100)) $((H*36/100))
win_activate ${ACTIVE:-dolphin}; sleep 3; win_list > "$OUT/windows.txt"
shot windows
