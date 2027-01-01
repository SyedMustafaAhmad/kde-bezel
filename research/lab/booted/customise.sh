#!/bin/bash
# customise.sh - (user, in the session) a desktop that its owner has customised heavily. Test material only.
q() { "$@" >/dev/null 2>&1; }
js() { busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1"; }
k() { kwriteconfig6 --file "$1" --group "$2" --key "$3" --notify -- "$4"; }
mkdir -p ~/.local/share/icons/stubicons ~/Pictures
printf '[Icon Theme]\nName=Stub Icons\nInherits=breeze\nDirectories=\n' > ~/.local/share/icons/stubicons/index.theme
magick -size 1920x1200 xc:#556677 ~/Pictures/mine.png
q plasma-apply-lookandfeel -a org.kde.breezedark.desktop; sleep 2
q plasma-apply-cursortheme Breeze_Light; q plasma-apply-desktoptheme breeze-light
k kdeglobals Icons Theme stubicons
k kdeglobals KDE widgetStyle Fusion
k kdeglobals General AccentColor 10,150,80; k kdeglobals General LastUsedCustomAccentColor 10,150,80; k kdeglobals General accentColorFromWallpaper false
q plasma-apply-colorscheme BreezeClassic; sleep 1
k kdeglobals Colors:View BackgroundNormal 1,2,3; k kdeglobals Colors:Button BackgroundNormal 4,5,6        # two individually edited colours
k kdeglobals General font 'Noto Sans,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
k ksplashrc KSplash Engine none; k ksplashrc KSplash Theme None
k kwinrc org.kde.kdecoration2 ButtonsOnLeft XIA; k kwinrc org.kde.kdecoration2 BorderSize Normal; k breezerc Common OutlineIntensity OutlineHigh
js 'var p = new Panel; p.location = "top"; p.height = 30; p.hiding = "autohide"; p.addWidget("org.kde.plasma.digitalclock"); print(panels().length)'
q plasma-apply-wallpaperimage ~/Pictures/mine.png
A=$(busctl --user call org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities AddActivity s Second | cut -d'"' -f2); sleep 3
busctl --user call org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities SetCurrentActivity s "$A" >/dev/null; sleep 3
js "desktopsForActivity('$A').forEach(d => { d.wallpaperPlugin = 'org.kde.color'; d.currentConfigGroup = ['Wallpaper','org.kde.color','General']; d.writeConfig('Color','10,20,30'); print(d.id) })"
echo "activities, desktops, panels:"; js "print(activities().length + ' ' + desktops().length + ' ' + panels().length)"
