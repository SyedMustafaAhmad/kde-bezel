#!/bin/bash
# The default wallpaper named by a Plasma Style is read once per plasmashell process: start on a style that names one (Kubuntu's), switch, refresh, restart.
. /repo/plasma66/lib66.sh; export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share
p=$(pgrep -x plasmashell | head -1); while IFS= read -r -d '' v; do case $v in XDG_*|WAYLAND_DISPLAY=*|QT_*|KDE_*|DISPLAY=*) export "$v";; esac; done < /proc/$p/environ
cp -r /lab/f66/. "$XDG_DATA_HOME/"; ln -s wallpapers/F66Wall "$XDG_DATA_HOME/F66Wall"; sed -i 's/F66Wall/F66User/' /dev/null
S='d.currentConfigGroup=["Wallpaper","org.kde.image","General"];'
ref() { js "desktops().forEach(d=>{$S d.writeConfig('Image','file:///usr/share/wallpapers/Next/');d.writeConfig('Image','')})" >/dev/null; sleep 4; }
la org.example.f66.dark; sleep 4; ref; st "dark applied, default refreshed in the same process"
plasmashell --replace >/dev/null 2>&1 & sleep 9; st "plasmashell restarted"
la org.example.f66.light; sleep 4; st "light, live"
D=$XDG_DATA_HOME/plasma/look-and-feel; for v in dark light; do printf '\n[Wallpaper]\nImage=F66User\n' >> $D/org.example.f66.$v/contents/defaults; done
ref; st "Global Themes now also name [Wallpaper] Image=F66User; light, refreshed"
la org.kubuntu.desktop; sleep 4; ref; st "org.kubuntu.desktop, refreshed"
la org.example.f66.dark; sleep 4; ref; st "dark, refreshed"
