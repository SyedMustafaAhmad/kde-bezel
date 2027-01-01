#!/bin/bash
# Runs 2 and 3 (live part): kded6 look-and-feel auto-switcher + knighttimed with a hand-made day/night schedule,
# and an inotify watch on ~/.config/kdedefaults/package and ~/.config/kdeglobals.
#   rig.sh env FRESH=1 KDED=1 PRE=/repo/v2/pre.sh /repo/rig/session.sh v2-x23 1920x1200 /repo/v2/x23-live.sh
. /repo/v2/lib.sh
D=org.example.bezelv2.dark; L=org.example.bezelv2.light
kk() { kwriteconfig6 --file kdeglobals --group KDE --key "$@"; }
nt() { kwriteconfig6 --file knighttimerc --group "$1" --key "$2" --notify "$3"; }
I=$HOME/inotify.log; : > "$I"
sleep 6
inotifywait -m -q --format '%w%f %e' -e modify -e close_write -e moved_to -e create -e delete "$XDG_CONFIG_HOME/kdedefaults" "$XDG_CONFIG_HOME" >> "$I" 2>&1 &
sleep 1
step() { # label settle-seconds cmd...   -> runs cmd, waits, prints inotify event counts for the two files and the key dump
  local l=$1 s=$2; shift 2; local n0; n0=$(wc -l < "$I")
  "$@" > /dev/null 2>&1; sleep "$s"
  lk "$l"
  tail -n +$((n0 + 1)) "$I" | sed "s#$XDG_CONFIG_HOME/##" | grep -E '^(kdedefaults/package|kdeglobals|kdedefaults/kdeglobals) ' | sort | uniq -c | sed 's/^/        inotify: /'
}
hm() { date -d "$1" +%H:%M:00; }   # KConfig stores a QTime as QTime::toString(), i.e. hh:mm:ss (kconfiggroup.cpp:382-383, 1065-1067)
day()   { nt Times SunriseStart "$(hm '-3 hours')"; nt Times SunsetStart "$(hm '+3 hours')"; }   # morning passed, evening ahead
night() { nt Times SunriseStart "$(hm '-6 hours')"; nt Times SunsetStart "$(hm '-3 hours')"; }   # evening passed

echo "clock: $(date '+%F %T %Z')"
qdbus6 org.kde.kded6 /kded org.kde.kded6.loadSecondPhase > /dev/null 2>&1; sleep 2
echo "auto-switcher module loaded: $(qdbus6 org.kde.kded6 /kded org.kde.kded6.loadedModules 2>/dev/null | grep -c lookandfeelautoswitcher)"
kwriteconfig6 --file knighttimerc --group General --key Source Times
kwriteconfig6 --file knighttimerc --group Times --key TransitionDuration 60
day
kk AutomaticLookAndFeelOnIdle --type bool false          # switch at once instead of waiting for idleness (default: true, 5 s)

echo; echo "===== run 3: writes of kdedefaults/package (static mode)"
lk "start"
step "apply dark (first time)"            5 plasma-apply-lookandfeel -a $D
step "apply dark again (same theme)"      5 plasma-apply-lookandfeel -a $D
step "apply light (different theme)"      5 plasma-apply-lookandfeel -a $L
step "apply light --resetLayout"         10 plasma-apply-lookandfeel -a $L --resetLayout
step "plasma-apply-colorscheme BreezeDark (not a theme change)" 4 plasma-apply-colorscheme BreezeDark
step "apply dark --keep-auto"             5 plasma-apply-lookandfeel -a $D --keep-auto

echo; echo "===== run 2A: automatic mode switched on with the two Default keys NOT set (schedule says: day)"
step "AutomaticLookAndFeel=true --notify" 8 kk AutomaticLookAndFeel --type bool --notify true
echo "  knighttimed running: $(qdbus6 | grep -c org.kde.NightTime)"
night; step "schedule changed to: night"  8 true
day;   step "schedule changed to: day"    8 true

echo; echo "===== run 2B: register the Bezel pair while automatic mode is on (schedule says: day)"
step "DefaultLightLookAndFeel=light --notify" 8 kk DefaultLightLookAndFeel --notify $L
step "DefaultDarkLookAndFeel=dark --notify"   8 kk DefaultDarkLookAndFeel --notify $D
night; step "schedule changed to: night"  8 true
day;   step "schedule changed to: day"    8 true
step "manual: -a dark --keep-auto during the day" 6 plasma-apply-lookandfeel -a $D --keep-auto
night; step "schedule changed to: night (already dark)" 8 true
day;   step "schedule changed to: day"    8 true
step "manual: -a dark WITHOUT --keep-auto" 6 plasma-apply-lookandfeel -a $D
night; day; step "schedule night then day after automatic mode was dropped" 8 true

echo; echo "===== run 2C: default idle behaviour (AutomaticLookAndFeelOnIdle unset = true, 5 s)"
kk AutomaticLookAndFeelOnIdle --delete --notify ''
step "AutomaticLookAndFeel=true --notify (day: expect light at once)" 8 kk AutomaticLookAndFeel --type bool --notify true
night; step "schedule changed to: night, after 12 s" 12 true
echo; echo "knighttimerc:"; cat "$XDG_CONFIG_HOME/knighttimerc" | tr "\n" " "; echo; echo "kded6 log (auto-switcher lines):"; grep -i -E "lookandfeel|global theme|transition" /lab/sessions/v2-x23/kded6.log | tail -60
