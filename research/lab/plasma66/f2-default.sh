#!/bin/bash
# Offscreen matrix: ways to declare a default wallpaper, asked from the real plug-in with an empty source. Works on any Plasma 6 rig.
. /repo/v2/lib.sh
fresh f2d; cp -r /lab/f66/. "$XDG_DATA_HOME/"; D=org.example.f66.dark; T=$XDG_DATA_HOME/plasma/desktoptheme; W=$XDG_DATA_HOME/plasma/look-and-feel/$D/contents/defaults
QML=$(command -v qml6 || echo /usr/lib/qt6/bin/qml)
ask() { printf '%-64s ' "$1"; timeout 20 "$QML" /repo/plasma66/default.qml 2>&1 | grep -o 'default ->.*' | sed "s#$XDG_DATA_HOME#~/.local/share#" || echo "(no answer)"; }
plasmashell --version 2>/dev/null
ask "stock Breeze"
q plasma-apply-lookandfeel -a $D >/dev/null
ask "style plasmarc: F66Wall"
ln -s wallpapers/F66Wall "$XDG_DATA_HOME/F66Wall"; ask "style plasmarc: F66Wall + symlink ~/.local/share/F66Wall"; rm "$XDG_DATA_HOME/F66Wall"
sed -i 's#^defaultWallpaperTheme=.*#defaultWallpaperTheme=wallpapers/F66Wall#' "$T"/f66-dark/plasmarc; ask "style plasmarc: wallpapers/F66Wall"
sed -i "s#^defaultWallpaperTheme=.*#defaultWallpaperTheme=$XDG_DATA_HOME/wallpapers/F66Wall#" "$T"/f66-dark/plasmarc; ask "style plasmarc: absolute path"
sed -i 's#^defaultWallpaperTheme=.*#defaultWallpaperTheme=NoSuchWall#' "$T"/f66-dark/plasmarc; ask "style plasmarc: NoSuchWall"
printf '\n[Wallpaper]\nImage=F66Wall\n' >> "$W"; ask "Global Theme [Wallpaper] Image=F66Wall"
sed -i 's#^Image=.*#Image=F66Wall\#dark#' "$W"; ask "Global Theme [Wallpaper] Image=F66Wall#dark"
sed -i 's#^Image=.*#Image=NoSuchWall#' "$W"; ask "Global Theme [Wallpaper] Image=NoSuchWall, style NoSuchWall"
