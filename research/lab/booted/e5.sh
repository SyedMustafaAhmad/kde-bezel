#!/bin/bash
# e5.sh - (user, in the session) remove one variant with the real System Settings module and see what is left and what breaks.
D=org.example.booted.dark; Li=org.example.booted.light; B=org.kde.breeze.desktop; S=~/.local/share; ST=~/.local/state/bootedtest
export QT_FORCE_STDERR_LOGGING=1
q() { "$@" >/dev/null 2>&1; }
k() { kwriteconfig6 --file kdeglobals --group KDE --key "$@"; }
wp() { /usr/lib/qt6/bin/qml /repo/booted/default-wallpaper.qml 2>&1 | grep -o 'default wallpaper.*' | sed 's#?.*##'; }
parts() { for p in plasma/look-and-feel/org.example.booted.{dark,light} color-schemes/BootedTest{Dark,Light}.colors plasma/desktoptheme/bootedtest-{dark,light} wallpapers/BootedTest; do [ -e $S/$p ] && printf '  present %s\n' $p || printf '  GONE    %s\n' $p; done; }
state() { echo "  package=$(cat ~/.config/kdedefaults/package) LnF=$(grep -s ^LookAndFeelPackage ~/.config/kdeglobals | cut -d= -f2) Auto=$(grep -s ^AutomaticLookAndFeel= ~/.config/kdeglobals) style=$(kreadconfig6 --file plasmarc --group Theme --key name) scheme=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme) anim=$(grep -s ^AnimationD ~/.config/kdeglobals)"; echo "  $(wp)"; }
nt() { kwriteconfig6 --file knighttimerc --group "$1" --key "$2" --notify "$3"; }; hm() { date -d "$1" +%H:%M:00; }
day() { nt Times SunriseStart "$(hm '-3 hours')"; nt Times SunsetStart "$(hm '+3 hours')"; }; night() { nt Times SunriseStart "$(hm '-6 hours')"; nt Times SunsetStart "$(hm '-3 hours')"; }
k DefaultLightLookAndFeel --notify $Li; k DefaultDarkLookAndFeel --notify $D
echo "== Breeze active"; q plasma-apply-lookandfeel -a $B; sleep 2; state
echo "== light active"; q kcmdrive apply $Li; sleep 2; state
echo "== dark active"; q kcmdrive apply $D; sleep 2; state; parts
echo "== watch the look-and-feel directory too"; sed -i 's#^PathChanged=.*#&\nPathChanged=%h/.local/share/plasma/look-and-feel#' ~/.config/systemd/user/bootedtest-follow.path; systemctl --user daemon-reload; systemctl --user restart bootedtest-follow.path
n=$(grep -c ' start ' $ST/sync.log)
echo "== System Settings: delete the LIGHT variant permanently"; kcmdrive remove $Li; sleep 2; parts; state; echo "  activations of the follower by the removal: $(( $(grep -c ' start ' $ST/sync.log) - n ))"
echo "== dark applied again after the removal"; q kcmdrive apply $D; sleep 2; state
echo "== Dark Mode switch off (its theme is gone)"; /usr/lib/qt6/bin/qml /repo/v2/toggle.qml -- off 2>&1 | grep before; sleep 3; state; plasma-apply-lookandfeel -a $Li; echo "  exit $?"
echo "== automatic schedule, day (its theme is gone)"; nt General Source Times; nt Times TransitionDuration 60; day; k AutomaticLookAndFeelOnIdle --type bool --notify false; k AutomaticLookAndFeel --type bool --notify true; sleep 8; state; ls -la ~/.config/kdedefaults/package | cut -c20-
echo "== schedule moves to night"; night; sleep 8; state
day; sleep 8; echo "== and back to day, left like this for the login test"; state
