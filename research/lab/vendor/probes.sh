#!/bin/bash
# probes.sh - run vendor-tests.sh on an untouched vendor desktop, then after changes a user would make
. /repo/vendor/vendor-tests.sh
echo "## untouched"; report
echo "## user changed: wallpaper, panel thickness, accent, animation speed, icons"
js 'var d=desktops()[0]; d.currentConfigGroup=["Wallpaper","org.kde.image","General"]; d.writeConfig("Image","file:///usr/share/wallpapers/Next/"); panels()[0].height=60;'
kwriteconfig6 --file kdeglobals --group General --key AccentColor 1,2,3; kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0.5; kwriteconfig6 --file kdeglobals --group Icons --key Theme HighContrast; sleep 1; report
