#!/bin/bash
# e4.sh custom|fresh - (host) complete undo. New home, optional customisation, baseline, install, use, undo, compare.
L=$(dirname "$(readlink -f "$0")"); B=$L/boot.sh; u() { $B user "$@"; }; K=$1
SH=${BOOT_SHARE:-/tmp/claude-0/s/451550809136/scratchpad/booted/share}; O=$SH/e4-$K-$(date +%H%M%S); mkdir -p "$O"; chmod 777 "$O"; OI=/lab/${O##*/}
D=org.example.booted.dark; Li=org.example.booted.light
save() { u bash -c "mkdir -p $OI/$1 && cp -a ~/.config $OI/$1/config && mkdir -p $OI/$1/share && cd ~/.local/share && cp -a \$(ls -A | grep -v -E '^(baloo|kactivitymanagerd|Trash)\$') $OI/$1/share/"; }
relog() { $B logout >/dev/null; $B login >/dev/null; sleep 9; }
$B newhome; $B login; sleep 10
[ "$K" = custom ] && { u /repo/booted/customise.sh; sleep 2; }
relog; relog; save 0base            # two logins so that the session's own first-run writes are in the baseline
relog; save 0control                # control: what one more login changes without any theme
echo "== control: differences caused by one plain logout and login"; python3 $L/difftree.py $O/0base $O/0control
save 1base
echo "== record"; time u /repo/booted/baseline.sh record /home/lab/.local/state/bootedtest/baseline
echo "== install and use"; u env TUNED=1 /repo/booted/install-follow.sh >/dev/null 2>&1
u kwriteconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel --notify $Li; u kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel --notify $D
u kcmdrive apply $D; sleep 3; u /usr/lib/qt6/bin/qml /repo/v2/toggle.qml -- off; sleep 4; relog; u /usr/lib/qt6/bin/qml /repo/v2/toggle.qml -- on; sleep 4; relog
u bash -c 'cut -c8-90 ~/.local/state/bootedtest/sync.log | grep -v done'; save 2used
echo "== while the theme was active (only what changed against the baseline, colours left out)"; python3 $L/difftree.py $O/1base $O/2used | grep -v -E 'Colors:|ColorEffects|ONLY AFTER'
echo "== undo step 0: follower off, extras off"; u bash -c 'systemctl --user disable --now bootedtest-follow.path bootedtest-follow.service 2>/dev/null; PKGBAK=$(cat ~/.config/kdedefaults/package); ST=~/.local/state/bootedtest; printf org.example.none > /dev/null; sed "s#^PKG=.*#PKG=/lab/none-id#" ~/.local/share/bootedtest/sync > /tmp/off; printf none > /lab/none-id; TAG=off sh /tmp/off; tail -8 $ST/sync.log | cut -c8-90'
echo "== undo A: only re-apply the previous theme"; u env NOKEYS=1 /repo/booted/baseline.sh undo /home/lab/.local/state/bootedtest/baseline; sleep 2; save 3themeonly; python3 $L/difftree.py $O/1base $O/3themeonly | grep -v 'ONLY AFTER' | tee $O/a.txt | grep -v Colors: | head -40; echo "   plus $(grep -c Colors: $O/a.txt) colour keys"
echo "== undo B: previous theme, then every recorded key"; time u /repo/booted/baseline.sh undo /home/lab/.local/state/bootedtest/baseline; sleep 3; save 4undone; python3 $L/difftree.py $O/1base $O/4undone
echo "== after one more login"; relog; save 5relogin; python3 $L/difftree.py $O/1base $O/5relogin
echo "raw trees: $O"
