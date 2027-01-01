#!/bin/bash
# First probe: is the session alive, what does it look like from inside?
sleep ${SETTLE:-6}
echo "== services on the bus"; qdbus6 | grep -E 'kde|KWin|plasma' | tr -s ' \n' ' '; echo
echo "== kwin supportInformation (compositing lines)"; qdbus6 org.kde.KWin /KWin org.kde.KWin.supportInformation 2>&1 | grep -i -E 'compositing|OpenGL (vendor|renderer|version)|Compositing Type|GLSL|Screen [0-9]|Geometry|Scale|Name:' | head -24
echo "== kscreen-doctor -o"; kscreen-doctor -o 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | head -20
echo "== panels/desktops via evaluateScript"
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'print("screens=" + screenCount + " geo=" + JSON.stringify(screenGeometry(0)) + " panels=" + panels().length + " desktops=" + desktops().length); var ps = panels(); for (var i = 0; i < ps.length; i++) { print("\npanel " + ps[i].id + " loc=" + ps[i].location + " h=" + ps[i].height + " floating=" + ps[i].floating + " lengthMode=" + ps[i].lengthMode + " align=" + ps[i].alignment + " hiding=" + ps[i].hiding + " opacity=" + ps[i].opacity + " widgets=" + ps[i].widgets().map(function(w){return w.type}).join(",")); }' 2>&1
echo "== config files now"; (cd "$XDG_CONFIG_HOME" && find . -type f | sort | tr '\n' ' '); echo
