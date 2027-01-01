#!/bin/bash
# Which value of plasmarc [Wallpaper] defaultWallpaperTheme works on 6.6, and which live action re-reads the default.
# PRE has already applied org.example.f66.dark before plasmashell started.
. /repo/plasma66/lib66.sh
D=org.example.f66.dark; L=org.example.f66.light; B=org.kde.breeze.desktop
T=$XDG_DATA_HOME/plasma/desktoptheme
val() { sed -i "s#^defaultWallpaperTheme=.*#defaultWallpaperTheme=$1#" "$T"/f66-*/plasmarc; }
restart() { plasmashell --replace >/dev/null 2>&1 & sleep 9; }
S='d.currentConfigGroup=["Wallpaper","org.kde.image","General"];'
candA() { js 'desktops().forEach(d=>d.reloadConfig())'; }
candC() { js "desktops().forEach(d=>{$S d.writeConfig('Image','file:///usr/share/wallpapers/Next/');d.writeConfig('Image','')})"; }
candD() { js "desktops().forEach(d=>{$S d.writeConfig('Image','file:///usr/share/wallpapers/Next/')})"; sleep 1; js "desktops().forEach(d=>{$S d.writeConfig('Image','')})"; }
candE() { js 'desktops().forEach(d=>{d.wallpaperPlugin="org.kde.color"})'; sleep 1; js 'desktops().forEach(d=>{d.wallpaperPlugin="org.kde.image"})'; }
candF() { js 'desktops().forEach(d=>{d.wallpaperPlugin="org.kde.color";d.wallpaperPlugin="org.kde.image"})'; }
sleep 8;                                        st "plasmashell started with dark active, value F66Wall"
val wallpapers/F66Wall; restart;                st "value wallpapers/F66Wall, plasmashell restarted"
la $L; sleep 5;                                 st "live: light"
la $B; sleep 5;                                 st "live: Breeze"
for c in A C D E F; do cand$c >/dev/null; sleep 4; st "  candidate $c (want: Next)"; done
la $D; sleep 5;                                 st "live: dark (no Image key except what D left)"
for c in A F C E D; do cand$c >/dev/null; sleep 4; st "  candidate $c (want: F66Wall dark)"; done
[ -n "${SHOT:-}" ] && /repo/plasma66/shot66.sh "/lab/$SHOT"
