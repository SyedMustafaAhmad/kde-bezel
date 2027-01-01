#!/bin/bash
echo "second login: package=$(cat ~/.config/kdedefaults/package) effective LookAndFeelPackage=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) PlasmaStyle=$(kreadconfig6 --file plasmarc --group Theme --key name) user layer: $(grep -n 'LookAndFeelPackage' ~/.config/kdeglobals || echo none)"
