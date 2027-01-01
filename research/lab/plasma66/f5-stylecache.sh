#!/bin/bash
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
echo "== running session, file date = now"
new now; r "nothing done, 6 s" 6
plasma-apply-lookandfeel -a $ID --keep-auto >/dev/null 2>&1; r "re-apply the Global Theme"
plasma-apply-desktoptheme f66-dark 2>&1 | grep -v QThread | sed 's/^/     /'; r "plasma-apply-desktoptheme same name"
other; r "plasma-apply-desktoptheme default, then back"
new now; restart; r "restart plasmashell"
echo "== file date not newer than the cache (archive or cp -p keeps old dates)"
new past; other; r "switch away and back"
restart; r "restart plasmashell"
touch "$T/metadata.json"; restart; r "touch metadata.json + restart"
new past; sed -i 's/"Version": "0.0.[0-9]*"/"Version": "0.0.2"/' "$T/metadata.json"; touch -d '2026-01-01' "$T/metadata.json"; other; r "new Version in metadata.json (old date), switch away/back"
new past; sed -i 's/"Version": "0.0.[0-9]*"/"Version": "0.0.3"/' "$T/metadata.json"; touch -d '2026-01-01' "$T/metadata.json"; restart; r "new Version (old date) + restart"
new past; rm -f "$XDG_CACHE_HOME"/plasma_theme_f66-dark*.kcache "$XDG_CACHE_HOME"/ksvg-elements*; restart; r "delete the cache files + restart"
new past; rm -f "$XDG_CACHE_HOME"/plasma_theme_f66-dark*.kcache "$XDG_CACHE_HOME"/ksvg-elements*; other; r "delete the cache files + switch away/back"
caches
