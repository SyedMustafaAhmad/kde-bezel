#!/bin/bash
# e2a.sh - activations and delay per theme change, by route; user overrides; environment.
ST=~/.local/state/bootedtest; D=org.example.booted.dark; Li=org.example.booted.light; B=org.kde.breeze.desktop
F=~/.config/kdedefaults/package
st() { # label wait cmd...
  local l=$1 w=$2; shift 2; local n0 t0 t1; n0=$(wc -l < $ST/sync.log); t0=$(date +%s.%N)
  "$@" >/dev/null 2>&1; t1=$(date +%s.%N); sleep "$w"
  local new; new=$(tail -n +$((n0+1)) $ST/sync.log)
  local m; m=$(stat -c %.Y $F); local d; d=$(echo "$new" | awk '/done/{t=$1} END{print t}')
  awk -v l="$l" -v n="$(echo "$new" | grep -c ' start ')" -v t1="$t1" -v t0="$t0" -v m="$m" -v d="${d:-0}" -v id="$(cat $F)" \
    'BEGIN{printf "%-46s activations=%d  command=%.2fs  package-written->extras-done=%s  id=%s\n", l, n, t1-t0, d?sprintf("%.0f ms",(d-m)*1000):"-", id}'
}
keys() { echo "   user file: Anim=$(grep -s ^AnimationDurationFactor ~/.config/kdeglobals) Shadow=$(grep -s ^ShadowStrength ~/.config/breezerc) Align=$(grep -s ^TitleAlignment ~/.config/breezerc) $(grep -s ^thickness ~/.config/plasmashellrc)"; }
ls ~/.local/state/bootedtest/extras | tr '\n' ' '; echo
echo "== A. command line"
st "apply dark (already active)" 3 plasma-apply-lookandfeel -a $D; keys
st "apply light" 3 plasma-apply-lookandfeel -a $Li; keys
st "apply Breeze" 3 plasma-apply-lookandfeel -a $B; keys
st "apply dark --keep-auto" 3 plasma-apply-lookandfeel -a $D --keep-auto; keys
echo "== B. Dark Mode switch of the Brightness and Color applet (pair registered)"
kwriteconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel --notify $Li
kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel --notify $D
st "switch off" 4 /usr/lib/qt6/bin/qml /repo/v2/toggle.qml -- off; keys
st "switch on" 4 /usr/lib/qt6/bin/qml /repo/v2/toggle.qml -- on; keys
echo "== C. automatic day/night (kded6 + knighttimed)"
nt() { kwriteconfig6 --file knighttimerc --group "$1" --key "$2" --notify "$3"; }
hm() { date -d "$1" +%H:%M:00; }
day() { nt Times SunriseStart "$(hm '-3 hours')"; nt Times SunsetStart "$(hm '+3 hours')"; }
night() { nt Times SunriseStart "$(hm '-6 hours')"; nt Times SunsetStart "$(hm '-3 hours')"; }
nt General Source Times; nt Times TransitionDuration 60; day
kwriteconfig6 --file kdeglobals --group KDE --key AutomaticLookAndFeelOnIdle --type bool --notify false
st "AutomaticLookAndFeel=true (day)" 8 kwriteconfig6 --file kdeglobals --group KDE --key AutomaticLookAndFeel --type bool --notify true; keys
st "schedule -> night" 8 night
st "schedule -> day" 8 day
kwriteconfig6 --file kdeglobals --group KDE --key AutomaticLookAndFeel --delete --notify ''
echo "== D. the user changes one extra while the theme is active"
plasma-apply-lookandfeel -a $D >/dev/null 2>&1; sleep 3; keys
kwriteconfig6 --file breezerc --group Windeco --key TitleAlignment --notify AlignRight
st "apply light" 3 plasma-apply-lookandfeel -a $Li; keys
st "apply Breeze" 3 plasma-apply-lookandfeel -a $B; keys
st "apply dark" 3 plasma-apply-lookandfeel -a $D; keys
echo "-- the user resets the animation speed to the default (System Settings deletes the key)"
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --delete --notify ''
st "apply light" 3 plasma-apply-lookandfeel -a $Li; keys
st "apply Breeze" 3 plasma-apply-lookandfeel -a $B; keys
echo "== log"; tail -60 $ST/sync.log | cut -c8- | grep -v XDG
echo "== loops: activations during 15 idle seconds"; n=$(grep -c ' start ' $ST/sync.log); sleep 15; echo $(( $(grep -c ' start ' $ST/sync.log) - n ))
echo "== unit state"; systemctl --user show bootedtest-follow.path bootedtest-follow.service -p Id,ActiveState,Result,NRestarts
