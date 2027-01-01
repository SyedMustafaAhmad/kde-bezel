#!/bin/bash
# e8.sh - (host) automatic day/night switching is already on when the theme is installed; a real sunset while logged out; undo in the other half of the day.
L=$(dirname "$(readlink -f "$0")"); B=$L/boot.sh; u() { $B user "$@"; }
SH=${BOOT_SHARE:-/tmp/claude-0/s/451550809136/scratchpad/booted/share}; O=$SH/e8-$(date +%H%M%S); mkdir -p $O; chmod 777 $O; OI=/lab/${O##*/}
D=org.example.booted.dark; Li=org.example.booted.light; BL=/home/lab/.local/state/bootedtest/baseline
w() { u kwriteconfig6 --file "$1" --group "$2" --key "$3" ${5:+--type $5} --notify "$4"; }
at() { date -d "$1" +%H:%M:%S; }
day() { w knighttimerc Times SunriseStart $(at '-3 hours'); w knighttimerc Times SunsetStart $(at '+3 hours'); }; night() { w knighttimerc Times SunriseStart $(at '-6 hours'); w knighttimerc Times SunsetStart $(at '-3 hours'); }
st() { echo "   $1: $(u bash -c 'echo "package=$(cat ~/.config/kdedefaults/package) auto=$(grep -s ^AutomaticLookAndFeel= ~/.config/kdeglobals | cut -d= -f2) pair=$(grep -s ^Default ~/.config/kdeglobals | cut -d= -f2 | paste -sd,) $(grep -s ^AnimationD ~/.config/kdeglobals)"')"; }
save() { u bash -c "mkdir -p $OI/$1 && cp -a ~/.config $OI/$1/config"; }
$B newhome; $B login; sleep 8
w knighttimerc General Source Times; w knighttimerc Times TransitionDuration 60; day; w kdeglobals KDE AutomaticLookAndFeel true bool; sleep 8; $B logout; $B login; sleep 8
night; sleep 14; st "night before the install"; save base-night; day; sleep 14; st "day before the install"; save base-day
echo "== A. files copied, baseline recorded, follower on, pair NOT registered"; u /repo/booted/baseline.sh record $BL; u env TUNED=1 /repo/booted/install-follow.sh >/dev/null 2>&1; sleep 3; st "nothing visible"
echo "== B. the installer registers the pair anyway: first the half that is not showing (dark), then the other"; w kdeglobals KDE DefaultDarkLookAndFeel $D; sleep 4; st "dark key written"; w kdeglobals KDE DefaultLightLookAndFeel $Li; sleep 4; st "light key written"
u bash -c 'for k in DefaultLightLookAndFeel DefaultDarkLookAndFeel; do XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file kdeglobals --group KDE --key $k --delete --notify ""; done'; sleep 5; st "keys removed again"
echo "== C. the user picks the pair on the Global Theme page (two boxes, Apply)"; u kcmdrive pair $Li $D; sleep 5; st "day"; night; sleep 14; st "night"; day; sleep 14; st "day again"
echo "== D. real sunset while logged out: sunset in 70 s, transition 60 s long"; w knighttimerc Times SunsetStart $(at '+70 seconds'); sleep 9; st "before"; $B logout; sleep 110; $B login; sleep 1; st "1 s after login"; sleep 8; st "9 s after login"; u bash -c 'tail -4 ~/.local/state/bootedtest/sync.log | cut -c8-75'
echo "== E. undo at night (installed by day)"; u systemctl --user disable --now bootedtest-follow.path bootedtest-follow.service 2>/dev/null; u env TAG=off /home/lab/.local/share/bootedtest/sync off; u /repo/booted/baseline.sh undo $BL; sleep 3; st "after undo"; save undone-night
python3 $L/difftree.py $O/base-night $O/undone-night | grep -v -i booted; day; sleep 14; st "then by day"; save undone-day; python3 $L/difftree.py $O/base-day $O/undone-day | grep -v -i booted
