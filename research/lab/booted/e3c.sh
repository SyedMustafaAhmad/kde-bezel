#!/bin/bash
# e3c.sh - (host) the follower's first write happens during a login (theme changed while logged out), with a panel whose thickness was never stored.
L=$(dirname "$(readlink -f "$0")"); B=$L/boot.sh; u() { $B user "$@"; }
$B newhome; $B login; sleep 8
u busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s 'var p = new Panel; p.location = "top"; p.height = 30; p.addWidget("org.kde.plasma.digitalclock")' >/dev/null; sleep 12
u env TUNED=1 /repo/booted/install-follow.sh >/dev/null 2>&1
echo "before: $(u /repo/booted/show-panels.sh)"; u grep -A1 'Defaults' /home/lab/.config/plasmashellrc
$B logout; u kwriteconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage org.example.booted.dark; $B login; sleep 8
u bash -c 'grep -E "panel|start" ~/.local/state/bootedtest/sync.log | cut -c8-70; head ~/.local/state/bootedtest/extras/panel*'
echo "active: $(u /repo/booted/show-panels.sh)"
u plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; sleep 4; echo "after leaving: $(u /repo/booted/show-panels.sh)"
