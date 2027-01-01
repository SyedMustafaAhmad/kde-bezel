#!/bin/bash
# e3.sh - (on the host) the login path. Uses boot.sh login/logout; the user is logged in when it starts.
L=$(dirname "$(readlink -f "$0")"); B=$L/boot.sh; u() { $B user "$@"; }
D=org.example.booted.dark; Li=org.example.booted.light
snap() { u bash -c 'cd ~/.config; for f in kdeglobals breezerc plasmashellrc plasmarc kwinrc ksplashrc kcminputrc kdedefaults/*; do [ -f $f ] && { echo "## $f"; cat $f; echo; }; done' | grep -v -E '^(performed|tiles)='; }
log() { u bash -c "tail -n +$1 ~/.local/state/bootedtest/sync.log" | cut -c8- | sed 's/XDG_CONFIG_DIRS=.*kdedefaults:[^ ]* /cfgdirs-ok /'; }
n() { u bash -c 'wc -l < ~/.local/state/bootedtest/sync.log'; }
state() { u bash -c 'echo "   package=$(cat ~/.config/kdedefaults/package) LnF=$(grep -s ^LookAndFeelPackage ~/.config/kdeglobals) focus=$(awk "/^\[Colors:View\]/{g=1} g&&/^DecorationFocus/{print;exit}" ~/.config/kdeglobals) $(grep -s ^ColorSchemeHash ~/.config/kdeglobals | cut -c1-24) border=$(grep -s BorderSize ~/.config/kdedefaults/kwinrc) | $(grep -s ^Anim ~/.config/kdeglobals) $(grep -s ^Shadow ~/.config/breezerc) $(grep -s ^thickness ~/.config/plasmashellrc)"; systemctl --user show bootedtest-follow.path bootedtest-follow.service -p Id,ActiveState,Result | paste -sd" "'; }
relog() { $B logout; "${@:-true}"; $B login; sleep 10; }
echo "== 0. test dark active"; u plasma-apply-lookandfeel -a $D >/dev/null 2>&1; sleep 4; state; snap > /tmp/e3.a
echo "== 1. plain logout and login"; k=$(n); relog; state; snap > /tmp/e3.b; echo "-- config diff:"; diff /tmp/e3.a /tmp/e3.b; echo "-- sync log:"; log $((k+1))
echo "== 2. theme files updated while logged out: accent 255,0,255 -> 0,200,0 and a new default BorderSize=Large"
upd() { u env ACCENT=0,200,0 EXTRA_DEFAULTS=$'\n[kwinrc][org.kde.kdecoration2]\nBorderSize=Large\n' /repo/booted/mkfix.sh /home/lab/.local/share; }
k=$(n); relog upd; state; log $((k+1)); echo "-- apply again by hand (--keep-auto):"; u plasma-apply-lookandfeel -a $D --keep-auto >/dev/null 2>&1; sleep 3; state
echo "== 3. change to Breeze while logged in, log in again"; u plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1; sleep 3; state; k=$(n); relog; state; log $((k+1))
echo "== 4. Breeze -> test dark one second before logging out (follower may not finish)"; u plasma-apply-lookandfeel -a $D >/dev/null 2>&1; k=$(n); relog; state; log $((k+1))
echo "== 5. automatic day/night on, day now; the schedule becomes night while logged out"
hm() { date -d "$1" +%H:%M:00; }
w() { u kwriteconfig6 --file "$1" --group "$2" --key "$3" ${5:+--type $5} --notify "$4"; }
w kdeglobals KDE DefaultLightLookAndFeel $Li; w kdeglobals KDE DefaultDarkLookAndFeel $D; w knighttimerc General Source Times; w knighttimerc Times TransitionDuration 60
w knighttimerc Times SunriseStart $(hm '-3 hours'); w knighttimerc Times SunsetStart $(hm '+3 hours'); w kdeglobals KDE AutomaticLookAndFeel true bool; sleep 9; state
echo "   saved schedule: $(u cat /home/lab/.local/state/lookandfeelautoswitcherstaterc | tail -1 | cut -c1-150)"
ngt() { w knighttimerc Times SunriseStart $(hm '-6 hours'); w knighttimerc Times SunsetStart $(hm '-3 hours'); }
k=$(n); relog ngt; state; log $((k+1)); u journalctl --user -b -o cat --no-pager -t kded6 -t startplasma-wayland | grep -i -E 'global theme|transition' | tail -5
echo "== 6. log in again at night"; k=$(n); relog; state; log $((k+1))
u kwriteconfig6 --file kdeglobals --group KDE --key AutomaticLookAndFeel --delete --notify ''
