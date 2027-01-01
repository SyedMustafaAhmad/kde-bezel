#!/bin/bash
# snap.sh HOME - print the look-related keys of the user layer and of kdedefaults (colour groups reduced to a count)
cd "$1/.config" || exit 1
for f in kdeglobals kwinrc kcminputrc plasmarc ksplashrc kscreenlockerrc breezerc plasmashellrc plasma-org.kde.plasma.desktop-appletsrc gtk-3.0/settings.ini; do
  [ -s "$f" ] || continue; echo "=== ~/.config/$f"
  case $f in
    kdeglobals) awk '/^\[/{g=$0; if(g ~ /^\[Color/){c++; skip=1}else{skip=0}} !skip&&NF{print} END{print "(+ " c+0 " [Colors:*]/[ColorEffects:*] groups)"}' $f;;
    *appletsrc) awk '/^\[/{g=$0} /^(plugin|wallpaperplugin|location|formfactor|lastScreen|Image|PreviewImage|launchers|icon|scaleIconsToFit|floating|iconSize|extraItems|AppletOrder|SystrayContainmentId)/{print g " " $0}' $f | grep -v 'plugin=org.kde.plasma.\(volume\|device\|battery\|brightness\|notif\|media\|network\|blue\|clip\|key\|print\|vault\|kscreen\|camera\|man\|weather\|input\)';;
    plasmashellrc) sed '/^\[Updates/,/^$/d' $f | grep .;;
    *) grep . "$f";;
  esac; done
echo "=== kdedefaults"; for f in kdedefaults/*; do echo "--- $f"; grep . "$f"; echo; done | awk '/^\[Color/{s=1;next} /^\[|^---/{s=0} !s'
