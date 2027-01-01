#!/bin/bash
. /repo/plasma66/lib66.sh; export XDG_CONFIG_HOME=$HOME/.config QT_QPA_PLATFORM=offscreen
p=$(pgrep -x plasmashell | head -1); tr '\0' '\n' < /proc/$p/environ | grep '^PATH='
st "second login, test theme dark active"; echo "package=$(cat $XDG_CONFIG_HOME/kdedefaults/package)"; grep -n 'ColorSchemeHash\|LookAndFeelPackage' $XDG_CONFIG_HOME/kdeglobals
