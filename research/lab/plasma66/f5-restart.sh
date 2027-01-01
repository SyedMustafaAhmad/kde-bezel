#!/bin/bash
# Third part, restart only, isolated: the new file has EXACTLY the same date as the old one (reproducible archives, NixOS, cp -p from a build tree).
# Is a Plasma Style updated in place shown with stale pictures on Frameworks 6.24?  One new colour per step; the panel colour says which file is on screen.
. /repo/plasma66/lib66.sh
T=$XDG_DATA_HOME/plasma/desktoptheme/f66-dark; SVG=$T/widgets/panel-background.svg; ID=org.example.f66.dark
pc() { magick xwd:/tmp/fb/Xvfb_screen0 -alpha off -crop 1x1+1000+1172 +repage -format '%[hex:u.p{0,0}]' info:; }
n=0; want=
new() { # write a new fill colour; mode: now | old (keep the previous file's date) | past (date before the cache file)
  n=$((n+1)); want=$(printf '%02X%02X40' $((n*17)) $((255-n*13))); cp -p "$SVG" /tmp/ref.svg
  sed "s/fill=\"#[0-9a-fA-F]*\"/fill=\"#$want\"/g" /tmp/ref.svg > "$SVG"
  case $1 in old) touch -r /tmp/ref.svg "$SVG";; past) touch -d '2026-01-01' "$SVG";; esac; }
r() { sleep "${2:-4}"; local c; c=$(pc); [ "$c" = "$want" ] && v=NEW || v="stale"; printf '  %-58s %-6s on screen=%s file=%s\n' "$1" "$v" "$c" "$want"; }
restart() { plasmashell --replace >/dev/null 2>&1 & sleep 7; }
other() { plasma-apply-desktoptheme default >/dev/null 2>&1; sleep 2; plasma-apply-desktoptheme f66-dark >/dev/null 2>&1; }
caches() { (cd "$XDG_CACHE_HOME"; ls -la --time-style=+%T | grep -i 'plasma_theme\|ksvg\|svgel' | awk '{print $6,$7,$5}' | tr '\n' ';'); echo; }
sleep 8; want=FF0000; r "start" 0; caches
find "$T" -type f -exec touch -d '2026-06-01' {} +      # every file of the style has one old date, as from a reproducible archive
restart; sleep 12; want=FF0000; r "all files dated 2026-06-01, restarted, 12 s for the cache to fill"; caches
for i in 1 2 3; do new old; restart; r "same date, new content, restart $i"; sleep 8; caches; done
new old; kquitapp6 plasmashell >/dev/null 2>&1 || qdbus6 org.kde.plasmashell /MainApplication quit; sleep 3; plasmashell --no-respawn >/dev/null 2>&1 & sleep 10; r "same date, new content, clean quit then start"
