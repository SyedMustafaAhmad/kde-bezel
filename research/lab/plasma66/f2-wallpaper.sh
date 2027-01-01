#!/bin/bash
# Global Theme without [Wallpaper] + Plasma Style whose plasmarc names the default wallpaper; how to refresh the default live.
. /repo/plasma66/lib66.sh
D=org.example.f66.dark; L=org.example.f66.light
sleep 8; st "fresh Breeze profile"
la $D; sleep 6; st "apply dark (nothing else done)"
echo "-- refresh candidates, desktop has no Image key"
js 'desktops().forEach(d=>d.reloadConfig())'; sleep 3; st "A: desktop.reloadConfig()"
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.refreshCurrentShell >/dev/null 2>&1; sleep 9; st "B: refreshCurrentShell (restarts plasmashell)"
la $L; sleep 6; st "apply light (default already from F66Wall)"
la $D; sleep 6; st "apply dark again"
la org.kde.breeze.desktop; sleep 6; st "apply Breeze (default should be Next)"
js 'desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper","org.kde.image","General"];d.writeConfig("Image","file:///usr/share/wallpapers/Next/");d.writeConfig("Image","")})'; sleep 4; st "C: writeConfig Image=Next then empty, one script"
js 'desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper","org.kde.image","General"];d.writeConfig("Image","file:///usr/share/wallpapers/Next/")})'; sleep 2
js 'desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper","org.kde.image","General"];d.writeConfig("Image","")})'; sleep 4; st "D: the same in two scripts, 2 s apart"
la $D; sleep 6; st "apply dark"
js 'desktops().forEach(d=>{d.wallpaperPlugin="org.kde.color"})'; sleep 2; js 'desktops().forEach(d=>{d.wallpaperPlugin="org.kde.image"})'; sleep 4; st "E: wallpaperPlugin color -> image"
[ -n "${SHOT:-}" ] && /repo/plasma66/shot66.sh "/lab/$SHOT"
grep -v '^$' "$XDG_CONFIG_HOME/plasma-org.kde.plasma.desktop-appletsrc" | grep -n -A3 'Wallpaper' | head -20
