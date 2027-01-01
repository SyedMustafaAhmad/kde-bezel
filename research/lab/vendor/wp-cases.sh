#!/bin/bash
# wp-cases.sh - values a desktop may hold on CachyOS and what the wallpaper test says
. /repo/vendor/vendor-tests.sh
for v in "" /usr/share/wallpapers/cachyos-wallpapers/north.png file:///usr/share/wallpapers/CachyOS-North/ "file:///usr/share/wallpapers/CachyOS-North#dark" file:///usr/share/wallpapers/Next/ /home/me/cat.jpg; do wallpaper_is_vendor org.kde.image "$v" && r=vendor || r=USER; echo "Image='$v' -> $r"; done
wallpaper_is_vendor org.kde.color "" && echo "plugin org.kde.color -> vendor" || echo "plugin org.kde.color -> USER"
