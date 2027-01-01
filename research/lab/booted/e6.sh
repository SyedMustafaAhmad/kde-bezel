#!/bin/bash
# e6.sh - (user, in the session) restyle existing panels, restore through the API, compare plasmashellrc with the original text; then save/restore a whole layout.
F=~/.config/plasmashellrc; A=~/.config/plasma-org.kde.plasma.desktop-appletsrc; W=/lab/e6; mkdir -p $W
js() { busctl --user --timeout=10 call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1" | sed 's/^s "//; s/"$//; s/\\n/\n/g'; }
pv() { grep -v -E '^(performed)' $F | sed -n '/PlasmaViews/,$p'; }
show='panels().forEach(p => print([p.id,p.location,p.height,p.floating,p.opacity,p.lengthMode,p.hiding,p.alignment].join(" ") + "\n"))'
busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s 'var p = new Panel; p.location = "top"; p.addWidget("org.kde.plasma.digitalclock")' >/dev/null; sleep 3
cp $F $W/orig.rc; echo "== original (stock panel plus a second one)"; pv; js "$show"
echo "== restyle: floating true, height 40, opacity translucent, lengthMode fit"
before=$(js 'print(panels().map(p => [p.id,p.height,p.floating,p.opacity,p.lengthMode].join(",")).join(";"))')
js 'panels().forEach(p => { p.floating = true; p.height = 40; p.opacity = "translucent"; p.lengthMode = "fit" })'; sleep 3; pv; js "$show"
echo "== restore through the API from: $before"
IFS=';'; for r in $before; do IFS=, read -r id h fl op lm <<< "$r"; js "var p = panelById($id); p.floating = $fl; p.height = $h; p.opacity = '$op'; p.lengthMode = '$lm'"; done; unset IFS; sleep 3
js "$show"; echo "-- diff of plasmashellrc against the original:"; diff $W/orig.rc $F && echo identical
echo "== the same, then delete the keys that were absent with kwriteconfig6 while plasmashell runs"
for id in $(grep -o '^\[PlasmaViews\]\[Panel [0-9]*\]$' $W/orig.rc | grep -o '[0-9]*'); do
  for k in floating panelOpacity panelLengthMode; do awk -v g="[PlasmaViews][Panel $id]" -v k="$k" '/^\[/{c=$0} c==g && index($0,k"=")==1{f=1} END{exit !f}' $W/orig.rc || XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file plasmashellrc --group PlasmaViews --group "Panel $id" --key $k --delete ''; done
  awk -v g="[PlasmaViews][Panel $id][Defaults]" '/^\[/{c=$0} c==g && /^thickness=/{f=1} END{exit !f}' $W/orig.rc || XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file plasmashellrc --group PlasmaViews --group "Panel $id" --group Defaults --key thickness --delete ''
done; diff $W/orig.rc $F && echo identical
js 'panels()[0].height = panels()[0].height + 2; '; sleep 2; js 'panels()[0].height = panels()[0].height - 2'; sleep 2; echo "-- after plasmashell wrote the file again:"; diff $W/orig.rc $F && echo identical
echo "-- after a restart of plasmashell:"; systemctl --user restart plasma-plasmashell.service; sleep 6; diff $W/orig.rc $F && echo identical; js "$show"
echo "== whole layout: stop the shell, save, replace the layout, restore"
systemctl --user stop plasma-plasmashell.service; cp $A $W/a; cp $F $W/f; systemctl --user start plasma-plasmashell.service; sleep 6
echo "-- does a plain restart change the files?"; diff $W/a $A && diff $W/f $F && echo identical
js "$show" > $W/shown1; js 'desktops().forEach(d => { d.wallpaperPlugin = "org.kde.color" }); panels()[1].remove(); var p = new Panel; p.location = "left"; p.addWidget("org.kde.plasma.kickoff"); p.height = 90' ; sleep 3; echo "-- while replaced:"; js "$show"
systemctl --user stop plasma-plasmashell.service; cp $W/a $A; cp $W/f $F; systemctl --user start plasma-plasmashell.service; sleep 10
js "$show" > $W/shown2; echo "-- files after restore:"; python3 -V >/dev/null 2>&1; diff $W/a $A && diff $W/f $F && echo identical; echo "-- shown:"; diff $W/shown1 $W/shown2 && echo identical
busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s 'print(desktops()[0].wallpaperPlugin)'
echo "-- and after another stop (everything flushed):"; systemctl --user stop plasma-plasmashell.service; diff $W/a $A && diff $W/f $F && echo identical; systemctl --user start plasma-plasmashell.service
echo "plasmashell restarts counted by systemd: $(systemctl --user show -P NRestarts plasma-plasmashell)"; busctl --user --list call org.kde.plasmashell /PlasmaShell org.freedesktop.DBus.Peer Ping >/dev/null 2>&1; ls /usr/bin/qdbus* /usr/lib/qt6/bin/qdbus* 2>/dev/null
