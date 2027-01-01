#!/bin/bash
# Run 1 (live part): kded6 accent service + plasmashell. The shell's "wallpaper colour arrived" call is simulated with the
# same D-Bus call plasmashell makes (shell/desktopview.cpp:579-586): org.kde.plasmashell.accentColor /AccentColor setAccentColor(uint argb).
. /repo/v2/lib.sh
ID=org.example.bezelv2.dark
kw() { kwriteconfig6 --file kdeglobals --group General --key "$@"; }
sleep 6
echo "kded modules: $(qdbus6 org.kde.kded6 /kded org.kde.kded6.loadedModules 2>&1 | tr '\n' ' ')"
echo "accent service on the bus: $(qdbus6 | grep -c 'org.kde.plasmashell.accentColor')"
show "start: profile has accentColorFromWallpaper=true and AccentColor=34,139,34 (written before the session)"
echo "== real wallpaper change with accent-from-wallpaper on: does plasmashell deliver a colour here?"
q plasma-apply-wallpaperimage "$XDG_DATA_HOME/wallpapers/BezelV2"; sleep 6
echo "  AccentColor now: $(ini "$XDG_CONFIG_HOME/kdeglobals" General AccentColor)   PlasmaShell.color: $(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.color 2>&1)"
echo "== simulated wallpaper colour 0xffc05a1a (192,90,26) while accentColorFromWallpaper=true"
qdbus6 org.kde.plasmashell.accentColor /AccentColor setAccentColor 4290796058; sleep 2
show "after setAccentColor(192,90,26) with the setting on"
echo "== apply the theme in this state"
q plasma-apply-lookandfeel -a $ID; sleep 3
show "after plasma-apply-lookandfeel (setting still on)"
echo "== installer sequence: clear both keys with --notify, re-apply"
dbus-monitor --session "type='signal',interface='org.kde.kconfig.notify'" > "$HOME/notify.log" 2>&1 & MON=$!
sleep 1
kw accentColorFromWallpaper --delete --notify ''; kw AccentColor --delete --notify ''
q plasma-apply-lookandfeel -a $ID; sleep 3
kill $MON; grep -c 'member=ConfigChanged' "$HOME/notify.log" | sed 's/^/  ConfigChanged signals seen: /'
grep -A6 'path=/kdeglobals' "$HOME/notify.log" | grep -E 'string "' | sort | uniq -c | sed 's/^/    /' | head -20
show "after clearing + re-apply"
echo "== a later wallpaper colour event must now be ignored"
qdbus6 org.kde.plasmashell.accentColor /AccentColor setAccentColor 4280453922; sleep 2
show "after a simulated wallpaper colour 34,139,34 with the setting off"
echo "== gtk colours.css selected colour (kded gtkconfig): $(grep -h 'theme_selected_bg_color_breeze' "$XDG_CONFIG_HOME/gtk-3.0/colors.css" 2>/dev/null | head -1)"
