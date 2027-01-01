#!/bin/bash
# e3b.sh - (host) login path again with a clean ledger, then without lingering (the normal desktop case).
L=$(dirname "$(readlink -f "$0")"); B=$L/boot.sh; u() { $B user "$@"; }
D=org.example.booted.dark
state() { u bash -c 'echo "   package=$(cat ~/.config/kdedefaults/package) | $(grep -s ^Anim ~/.config/kdeglobals) $(grep -s -E "^(Shadow|Title)" ~/.config/breezerc | paste -sd" ") $(grep -s ^thickness ~/.config/plasmashellrc)"; systemctl --user show bootedtest-follow.path bootedtest-follow.service -p Id,ActiveState,Result | paste -sd" "'; }
tl() { u bash -c "tail -$1 ~/.local/state/bootedtest/sync.log" | cut -c8- | sed 's/XDG_CONFIG_DIRS=.*kdedefaults:[^ ]* /cfgdirs-ok /'; }
relog() { $B logout; "$@"; $B login; sleep 10; }
u plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; sleep 3
u bash -c 'for f in ~/.local/state/bootedtest/extras/*; do : > $f; done; kwriteconfig6 --file breezerc --group Windeco --key TitleAlignment --delete ""'
echo "== clean start (Breeze)"; state
echo "== test dark"; u plasma-apply-lookandfeel -a $D >/dev/null 2>&1; sleep 3; state
echo "== relogin"; relog true; state; tl 2
echo "== back to Breeze, relogin (does kded write AnimationDurationFactor back?)"; u plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; sleep 3; state; relog true; state
echo "== lingering off: the user manager ends with the session"; $B root loginctl disable-linger lab
u plasma-apply-lookandfeel -a $D >/dev/null 2>&1; sleep 3; state
relog sleep 14; state; tl 2; $B root loginctl --no-pager | head -4
echo "   user manager restarted: $(u systemctl --user show -p UserspaceTimestamp)"
echo "== theme change after that login"; u plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; sleep 3; state
$B root loginctl enable-linger lab
