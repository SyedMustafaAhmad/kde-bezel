#!/bin/bash
. /repo/plasma66/lib66.sh; export XDG_CONFIG_HOME=$HOME/.config
p=$(pgrep -x plasmashell | head -1); echo "== environment of plasmashell"; tr '\0' '\n' < /proc/$p/environ | grep -E '^(XDG_CONFIG_DIRS|XDG_DATA_DIRS|PATH|XDG_CURRENT)'
export XDG_CONFIG_DIRS=$(tr '\0' '\n' < /proc/$p/environ | sed -n 's/^XDG_CONFIG_DIRS=//p')
echo "== files in ~/.config after the first login"; (cd "$HOME/.config"; find . -type f | sort)
for f in kdeglobals kwinrc plasmarc ksplashrc kcminputrc breezerc kscreenlockerrc plasmashellrc; do [ -s "$HOME/.config/$f" ] && { echo "== ~/.config/$f"; grep -v '^$' "$HOME/.config/$f" | grep -v '^performed=' | grep -v -i '^\(Background\|Foreground\|Decoration\)' | head -60; }; done
echo "== kdedefaults"; for f in "$HOME"/.config/kdedefaults/*; do echo "-- $(basename "$f")"; grep -v '^$' "$f"; echo; done
echo "== effective values"; for k in LookAndFeelPackage DefaultLightLookAndFeel DefaultDarkLookAndFeel AutomaticLookAndFeel; do echo "$k=$(kreadconfig6 --file kdeglobals --group KDE --key $k)  user layer: $(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file kdeglobals --group KDE --key $k --default '(absent)')"; done
echo "== desktop"; img; echo; grep -n -B1 -A6 'Wallpaper' "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
js 'panels().forEach(p=>print("location="+p.location+" height="+p.height+" floating="+p.floating+" lengthMode="+p.lengthMode+" hiding="+p.hiding+" opacity="+p.opacity+" ["+p.widgets().map(w=>w.type.replace("org.kde.plasma.","")).join(",")+"]"))'
/repo/plasma66/shot66.sh /lab/$(basename "$HOME").png
