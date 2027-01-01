#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Checks the automatic part on a booted system (research/lab/booted/boot.sh): run "a", log out and in, run "b"; "busy" on its own.
# Expects bin/, dist/ and install.sh under /lab. Prints the state after each step; picking a theme is all it does.
k() { kreadconfig6 --file "$1" --group "$2" --key "$3"; }
img() { busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "var d=desktops()[0]; d.currentConfigGroup=['Wallpaper','org.kde.image','General']; print(d.readConfig('Image'))"; }
st() { echo "$1: theme=$(k kdeglobals KDE LookAndFeelPackage) speed=$(k kdeglobals KDE AnimationDurationFactor) konsole=$(k konsolerc 'Desktop Entry' DefaultProfile) img=$(img) unit=$(systemctl --user is-active bezel.path)/$(systemctl --user show -p Result --value bezel.service)"; }
case $1 in
busy)   # the shell does not answer for 6 s while the theme changes three times
   sh /lab/install.sh --no-open >/dev/null; P=$(pgrep -x plasmashell); kill -STOP "$P"; (sleep 6; kill -CONT "$P") &
   for t in bezel.dark bezel.light org.kde.breeze.desktop; do plasma-apply-lookandfeel -a $t >/dev/null 2>&1; sleep 2; done; sleep 9
   st "must be empty"; ~/.local/bin/bezel dark >/dev/null; sleep 3; st "must be Bezel Dark"; ~/.local/bin/bezel uninstall ;;
a) sh /lab/install.sh --no-open | tail -3; st installed
   plasma-apply-lookandfeel -a bezel.dark --keep-auto >/dev/null 2>&1; sleep 2; st "picked Bezel Dark"
   plasma-apply-lookandfeel -a bezel.light >/dev/null 2>&1; sleep 2; st "switched to light"
   plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; sleep 2; st "picked Breeze"
   for i in 1 2 3 4; do plasma-apply-lookandfeel -a bezel.dark >/dev/null 2>&1; plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; done; plasma-apply-lookandfeel -a bezel.dark >/dev/null 2>&1; sleep 3; st "9 quick changes, ends on Bezel Dark"
   kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 1.5; ~/.local/bin/bezel layout on; sleep 3; st "user sets speed 1.5, Bezel panel on" ;;
b) sleep 4; st "after logging out and in"; ~/.local/bin/bezel layout off; sleep 6
   plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; sleep 2; st "picked Breeze, speed is the user's"
   plasma-apply-lookandfeel -a bezel.light >/dev/null 2>&1; sleep 2; st "Bezel Light"
   plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; sleep 2
   echo "both themes deleted, as System Settings does it"; rm -r ~/.local/share/plasma/look-and-feel/bezel.dark ~/.local/share/plasma/look-and-feel/bezel.light; sleep 4
   st "afterwards"; find ~/.local ~/.config -iname '*bezel*'; k kdeglobals KDE DefaultDarkLookAndFeel
   journalctl --user -u bezel.service --no-pager 2>/dev/null | grep -i -E 'bezel:|fail' | head ;;
esac
