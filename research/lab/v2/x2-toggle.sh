#!/bin/bash
# Run 2 (quick toggle): the Dark Mode switch of the Brightness and Color applet, driven through its QML singleton.
#   rig.sh dbus-run-session -- /repo/v2/x2-toggle.sh
. /repo/v2/lib.sh
D=org.example.bezelv2.dark; L=org.example.bezelv2.light
kk() { kwriteconfig6 --file kdeglobals --group KDE --key "$@"; }
t() { /usr/lib/qt6/bin/qml /repo/v2/toggle.qml -- "$1" 2>&1 | grep -E 'before:|rror' | sed 's/^qml: /    /'; sleep 4; }
fresh x2t; install_fix
q plasma-apply-lookandfeel -a $D;  lk "Bezel dark applied, pair NOT registered"
t read
echo "  switch ON:";  t on;  lk "after switching the toggle ON"
echo "  switch OFF:"; t off; lk "after switching the toggle OFF"
echo "== register the pair, apply dark"
kk DefaultLightLookAndFeel --notify $L; kk DefaultDarkLookAndFeel --notify $D
q plasma-apply-lookandfeel -a $D;  lk "Bezel dark applied, pair registered"
t read
echo "  switch OFF:"; t off; lk "after switching the toggle OFF"
echo "  switch ON:";  t on;  lk "after switching the toggle ON"
echo "== the toggle and automatic mode"
kk AutomaticLookAndFeel --type bool --notify true; lk "AutomaticLookAndFeel=true"
echo "  switch OFF:"; t off; lk "after switching the toggle OFF in automatic mode"
