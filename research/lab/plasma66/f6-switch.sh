#!/bin/bash
# Kubuntu session: what happens to its explicit wallpaper and its system-level pair when a third-party theme is applied and removed.
. /repo/plasma66/lib66.sh; export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share
p=$(pgrep -x plasmashell | head -1); export XDG_CONFIG_DIRS=$(tr '\0' '\n' < /proc/$p/environ | sed -n 's/^XDG_CONFIG_DIRS=//p') QT_QPA_PLATFORM=offscreen
cp -r /lab/f66/. "$XDG_DATA_HOME/"; ln -s wallpapers/F66Wall "$XDG_DATA_HOME/F66Wall"
k() { echo "   user: $(for x in LookAndFeelPackage DefaultLightLookAndFeel DefaultDarkLookAndFeel; do printf '%s=%s ' $x "$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file kdeglobals --group KDE --key $x --default '(absent)')"; done) effective: $(for x in LookAndFeelPackage DefaultLightLookAndFeel DefaultDarkLookAndFeel; do printf '%s ' "$(kreadconfig6 --file kdeglobals --group KDE --key $x)"; done) package=$(cat "$XDG_CONFIG_HOME/kdedefaults/package")"; }
st "first login"; k
kwriteconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel --notify org.example.f66.light; kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel --notify org.example.f66.dark
la org.example.f66.dark; sleep 6; st "test theme dark applied, pair registered"; k
js 'desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper","org.kde.image","General"];d.writeConfig("Image","")})'; sleep 5; st "Image cleared by script (explicit Kubuntu value removed)"
/repo/plasma66/shot66.sh /lab/kub-f66dark.png
la org.example.f66.light; sleep 5; st "test theme light"
echo "-- uninstall: pair keys deleted with lower layers hidden, Kubuntu theme re-applied, wallpaper value put back"
for x in DefaultLightLookAndFeel DefaultDarkLookAndFeel; do XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file kdeglobals --group KDE --key $x --delete --notify ''; done
la org.kubuntu.desktop; sleep 5; st "org.kubuntu.desktop applied"; k
js 'desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper","org.kde.image","General"];d.writeConfig("Image","file:///usr/share/wallpapers/Kubuntu#day-night")})'; sleep 5; st "Image restored"
la org.kde.breeze.desktop; sleep 4; st "plain Breeze on Kubuntu"; k
la org.example.f66.dark; mkdir -p "$HOME/.local/bin"; sleep 2
