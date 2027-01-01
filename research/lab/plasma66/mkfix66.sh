#!/bin/bash
# mkfix66.sh OUT - throwaway TEST fixtures for the Plasma 6.6 runs (crude flat colours, not product artwork). Run inside the rig.
#   colours come from ../v2/mkfix.sh (must have been run to /lab/v2/fix first)
#   org.example.f66.{dark,light}   Global Themes WITHOUT a [Wallpaper] group, each with its own Plasma Style
#   f66-dark, f66-light            Plasma Styles without a colours file; plasmarc names the default wallpaper package F66Wall
#   F66Wall                        wallpaper package: light set yellow, dark set purple
#   F66User                        a wallpaper "the user chose": green
set -eu
OUT=${1:?usage: mkfix66.sh OUT}; rm -rf "$OUT"
mkdir -p "$OUT"/{plasma/look-and-feel,plasma/desktoptheme,wallpapers,color-schemes}
cp /lab/v2/fix/color-schemes/* "$OUT/color-schemes/"
wp() { # id light-colour dark-colour
  local w="$OUT/wallpapers/$1"; mkdir -p "$w/contents/images"
  printf '{ "KPlugin": { "Id": "%s", "Name": "TEST %s", "License": "CC0-1.0", "Authors": [ { "Name": "lab" } ] } }\n' "$1" "$1" > "$w/metadata.json"
  for s in 1920x1200 1920x1080; do magick -size $s "xc:$2" -strip "$w/contents/images/$s.png"; done
  [ -z "${3:-}" ] || { mkdir "$w/contents/images_dark"; for s in 1920x1200 1920x1080; do magick -size $s "xc:$3" -strip "$w/contents/images_dark/$s.png"; done; }
}
wp F66Wall '#ffff00' '#800080'
wp F66User '#00c000'
style() { # id panel-fill
  local d="$OUT/plasma/desktoptheme/$1"; mkdir -p "$d/widgets"
  printf '{ "KPlugin": { "Id": "%s", "Name": "TEST %s", "Version": "0.0.1", "License": "CC0-1.0" }, "X-Plasma-API": "5.0" }\n' "$1" "$1" > "$d/metadata.json"
  printf '[Wallpaper]\ndefaultWallpaperTheme=F66Wall\ndefaultFileSuffix=.png\ndefaultWidth=1920\ndefaultHeight=1200\n' > "$d/plasmarc"
  sed "s/#ff7800/$2/g" /repo/testpkgs/desktoptheme/bezeltest-min/widgets/panel-background.svg > "$d/widgets/panel-background.svg"
}
style f66-dark '#ff0000'; style f66-light '#0000ff'
lnf() { # variant scheme icons
  local id=org.example.f66.$1 d="$OUT/plasma/look-and-feel/org.example.f66.$1"; mkdir -p "$d/contents/layouts"
  printf '{ "KPackageStructure": "Plasma/LookAndFeel", "KPlugin": { "Id": "%s", "Name": "TEST F66 %s", "License": "CC0-1.0", "Version": "0.0.1" }, "X-Plasma-APIVersion": "2" }\n' "$id" "$1" > "$d/metadata.json"
  printf '[kdeglobals][KDE]\nwidgetStyle=Breeze\n\n[kdeglobals][General]\nColorScheme=%s\n\n[kdeglobals][Icons]\nTheme=%s\n\n[plasmarc][Theme]\nname=f66-%s\n\n[kwinrc][org.kde.kdecoration2]\nlibrary=org.kde.breeze\ntheme=Breeze\n' "$2" "$3" "$1" > "$d/contents/defaults"
  cp /repo/v2/layout.js "$d/contents/layouts/org.kde.plasma.desktop-layout.js"
}
lnf dark BezelV2Dark breeze-dark; lnf light BezelV2Light breeze
