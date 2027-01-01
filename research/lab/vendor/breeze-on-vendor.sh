#!/bin/bash
# breeze-on-vendor.sh - what does choosing stock Breeze / Breeze Dark write on a system whose vendor default is another theme?
show() { echo "$1: package=$(cat ~/.config/kdedefaults/package) effective LookAndFeelPackage=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) user layer: $(grep -n 'LookAndFeelPackage' ~/.config/kdeglobals || echo none)"; }
show start
plasma-apply-lookandfeel -a org.kde.breeze.desktop --keep-auto >/dev/null 2>&1; sleep 2; show "after breeze"
plasma-apply-lookandfeel -a org.kde.breezedark.desktop --keep-auto >/dev/null 2>&1; sleep 2; show "after breezedark"
plasma-apply-lookandfeel -a org.kde.breeze.desktop --keep-auto >/dev/null 2>&1; sleep 2; show "after breeze again"
