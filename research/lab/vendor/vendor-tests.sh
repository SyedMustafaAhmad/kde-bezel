# vendor-tests.sh - candidate tests "is this still the vendor's?" (POSIX sh; source it). Read-only. Exit 0 = vendor's/untouched.
BZ_ABSENT='@@absent@@'
u() { XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file "$1" --group "$2" --key "$3" --default "$BZ_ABSENT"; }          # user's own file only
# system layers only: everything in XDG_CONFIG_DIRS except the user's kdedefaults
sysdirs() { printf '%s' "${XDG_CONFIG_DIRS:-/etc/xdg}" | tr : '\n' | grep -v '/kdedefaults/*$' | paste -sd: -; }
s() { XDG_CONFIG_HOME=/nonexistent XDG_CONFIG_DIRS=$(sysdirs) kreadconfig6 --file "$1" --group "$2" --key "$3" --default "${4-$BZ_ABSENT}"; }
active_id() { cat "${XDG_CONFIG_HOME:-$HOME/.config}/kdedefaults/package" 2>/dev/null || kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop; }
vendor_id() { s kdeglobals KDE LookAndFeelPackage org.kde.breeze.desktop; }
laf_dir() { ( IFS=:; for d in ${XDG_DATA_HOME:-$HOME/.local/share} ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do [ -d "$d/plasma/look-and-feel/$1" ] && { echo "$d/plasma/look-and-feel/$1"; exit; }; done ); }
js() { busctl --user --json=short call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1" | python3 -c 'import json,sys; print(json.load(sys.stdin)["data"][0],end="")'; }
# one line per desktop: id|plugin|Image
desktops_list() { js 'desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper",d.wallpaperPlugin,"General"]; print(d.id+"|"+d.wallpaperPlugin+"|"+d.readConfig("Image","")+"\n")})' | grep .; }
# is_vendor FILE GROUP KEY : the user's file has no such key, or its value is one the vendor put there: equal to the value of the system
# layers, to the vendor theme's own "defaults", or to the file in /etc/skel (accounts are created by copying it)
is_vendor() { v=$(u "$1" "$2" "$3"); [ "$v" = "$BZ_ABSENT" ] && return 0; [ "$v" = "$(s "$1" "$2" "$3")" ] && return 0
  d=$(laf_dir "$(vendor_id)"); [ -n "$d" ] && [ "$v" = "$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file "$d/contents/defaults" --group "$1" --group "$2" --key "$3" --default "$BZ_ABSENT")" ] && return 0
  [ -f "/etc/skel/.config/$1" ] && [ "$v" = "$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file "/etc/skel/.config/$1" --group "$2" --key "$3" --default "$BZ_ABSENT")" ]; }
# wallpaper_is_vendor PLUGIN IMAGE : unset; or the literal value written by the vendor theme's own scripts; or the value in /etc/skel.
# An explicit value that merely equals the vendor theme's default package counts as chosen: only the user can have written it.
wallpaper_is_vendor() { [ "$1" = org.kde.image ] || return 1; [ -z "$2" ] && return 0
  d=$(laf_dir "$(vendor_id)"); [ -n "$d" ] && grep -rqsF -e "\"$2\"" -e "'$2'" "$d/contents/plasmoidsetupscripts" "$d/contents/layouts" && return 0
  grep -qsxF "Image=$2" /etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc; }
# canonical description of all panels; the vendor's is computed from its own layout script
panels_now() { js 'print(panels().map(p=>[p.location,p.hiding,p.alignment,p.lengthMode,p.opacity,p.floating,p.height,p.widgets().map(w=>w.type).join(",")].join("|")).join("\n"))'; }
panels_vendor() { gu=$(js 'print(gridUnit)'); d=$(laf_dir "$(vendor_id)"); f=$d/contents/layouts/org.kde.plasma.desktop-layout.js; [ -f "$f" ] || f=$(laf_dir org.kde.breeze.desktop)/contents/layouts/org.kde.plasma.desktop-layout.js
  t=$(sed -n 's/.*loadTemplate(["'\'']\([^"'\'']*\).*/\1/p' "$f" | head -1); [ -n "$t" ] && f=/usr/share/plasma/layout-templates/$t/contents/layout.js
  w=$(sed 's,^ *//.*,,' "$f" | grep -o 'addWidget("[^"]*")' | cut -d'"' -f2 | grep -v kimpanel | paste -sd, -)
  fl=true; grep -q '^panel.floating *= *false' "$f" && fl=false
  e=$(sed -n 's/^panel.height *= *\([^;/]*.*\)/\1/p' "$f" | head -1 | sed 's,;.*,,; s,//.*,,'); h=$(js "print($(printf %s "$e" | sed "s/gridUnit/$gu/g"))")
  echo "bottom|none|center|fill|adaptive|$fl|$h|$w"; }
panels_are_vendor() { [ "$(panels_now)" = "$(panels_vendor)" ]; }
accent_untouched() { [ "$(u kdeglobals General AccentColor)" = "$BZ_ABSENT" ] && [ "$(kreadconfig6 --file kdeglobals --group General --key accentColorFromWallpaper --default false)" != true ]; }
animation_untouched() { is_vendor kdeglobals KDE AnimationDurationFactor; }
icons_untouched() { is_vendor kdeglobals Icons Theme; }   # only meaningful BEFORE a Global Theme is applied
report() { echo "active=$(active_id) vendor=$(vendor_id) laf_dir=$(laf_dir "$(vendor_id)")"
  desktops_list | while IFS='|' read -r i p img; do wallpaper_is_vendor "$p" "$img" && r=vendor || r=USER; echo "wallpaper desktop=$i plugin=$p image='$img' -> $r"; done
  panels_are_vendor && r=vendor || r=USER; echo "panels -> $r"; [ $r = USER ] && { echo "  now:    $(panels_now)"; echo "  vendor: $(panels_vendor)"; }
  accent_untouched && r=untouched || r=USER; echo "accent -> $r"; animation_untouched && r=untouched || r=USER; echo "animation -> $r (system layer: $(s kdeglobals KDE AnimationDurationFactor))"
  icons_untouched && r=untouched || r=USER; echo "icons -> $r"; echo "naive test (key present in the user file): animation=$(u kdeglobals KDE AnimationDurationFactor) icons=$(u kdeglobals Icons Theme) cursor=$(u kcminputrc Mouse cursorTheme)"; echo "splash user layer: $(u ksplashrc KSplash Engine)/$(u ksplashrc KSplash Theme)"; }
