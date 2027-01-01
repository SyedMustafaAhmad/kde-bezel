#!/bin/bash
# E6 (live session): where does the accent colour go, and does KWin react to a notified animation-speed change?
sleep 6
anim() { qdbus6 org.kde.KWin /KWin org.kde.KWin.supportInformation 2>/dev/null | grep -i -E 'animation' | tr '\n' ';'; echo; }
echo "== KWin animation lines (initial):   $(anim)"
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0.25; sleep 2
echo "== after plain kwriteconfig6 0.25:   $(anim)"
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 0.5; sleep 2
echo "== after --notify 0.5:               $(anim)"
qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure > /dev/null 2>&1; sleep 2
echo "== after KWin reconfigure:           $(anim)"
echo "== accent"
plasma-apply-colorscheme --accent-color '#ff7800' 2>&1 | tail -1; sleep 2
grep -rn -i 'accent' "$XDG_CONFIG_HOME" 2>/dev/null | sed "s#$XDG_CONFIG_HOME/##" | cut -c1-140
plasma-apply-lookandfeel -a org.example.bezeltest.dark > /dev/null 2>&1; sleep 4
echo "== accent keys after applying the Global Theme"
grep -rn -i 'accent' "$XDG_CONFIG_HOME" 2>/dev/null | sed "s#$XDG_CONFIG_HOME/##" | cut -c1-140
grep -n -E '^DecorationFocus' "$XDG_CONFIG_HOME/kdeglobals" | sort -u -t= -k2 | head -3
