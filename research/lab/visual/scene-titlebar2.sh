#!/bin/bash
# scene-titlebar2.sh - outline, corner and frame settings that lag by one reload: each is set, then reloaded twice; whole small window
. /repo/visual/lib.sh
B() { kwriteconfig6 --file breezerc --group "$1" --key "$2" -- "$3"; }
P() { awk "BEGIN{print int(($1)*$RIG_SCALE)}"; }
c() { for i in 1 2; do dbus-send --session --type=signal /KWin org.kde.KWin.reloadConfig; sleep 2; done; shot tmp; magick "$OUT/tmp.png" -crop "$(P 300)x$(P 230)+$(P 60)+$(P 70)" +repage "$OUT/o-$1.png"; }
settle 6; app konsole konsole; sleep 6; win_place konsole 90 100 240 170; win_activate konsole; sleep 1; c 1-stock
B Common OutlineEnabled false; c 2-no-outline; B Common OutlineEnabled true; B Common RoundedCorners false; c 3-roundedcorners-false; B Common RoundedCorners true
kwriteconfig6 --file kdeglobals --group KDE --key frameContrast --notify 0.6; c 4-framecontrast-0.6; kwriteconfig6 --file kdeglobals --group KDE --key frameContrast --notify 0.2
B Common ShadowSize ShadowVeryLarge; c 5-shadow-verylarge; B Common ShadowSize ShadowNone; c 6-shadow-none; rm "$OUT/tmp.png"
