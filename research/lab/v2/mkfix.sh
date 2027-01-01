#!/bin/bash
# mkfix.sh OUT - generate the v2 test fixtures inside the rig (nothing binary is stored in the repository).
#   OUT/color-schemes/BezelV2Dark.colors, BezelV2Light.colors   Breeze with an orange accent (255,120,0)
#   OUT/look-and-feel/org.example.bezelv2.{dark,light}/          Global Themes: Breeze style/decoration/cursors, own colours,
#                                                                own Plasma Style, wallpaper and splash, preview, layout script
#   OUT/desktoptheme/bezelv2/                                    minimal Plasma Style
#   OUT/wallpapers/BezelV2/                                      wallpaper package (two small PNGs per set)
set -eu
OUT=${1:?usage: mkfix.sh OUT}
rm -rf "$OUT"; mkdir -p "$OUT/color-schemes" "$OUT/look-and-feel" "$OUT/desktoptheme" "$OUT/wallpapers"

scheme() { # stock-name new-name "Display name" link-rgb
  grep -v '^Name\[' "/usr/share/color-schemes/$1.colors" \
    | sed -e 's/61,174,233/255,120,0/g' -e "s/^ForegroundLink=.*/ForegroundLink=$4/" \
          -e "s/^ColorScheme=.*/ColorScheme=$2/" -e "s/^Name=.*/Name=$3/" > "$OUT/color-schemes/$2.colors"
}
scheme BreezeDark  BezelV2Dark  "Bezel V2 Dark"  255,170,90
scheme BreezeLight BezelV2Light "Bezel V2 Light" 180,80,0

lnf() { # variant Display scheme icons
  local id=org.example.bezelv2.$1 d="$OUT/look-and-feel/org.example.bezelv2.$1"
  mkdir -p "$d/contents/splash" "$d/contents/previews" "$d/contents/layouts"
  cat > "$d/metadata.json" <<J
{
    "KPackageStructure": "Plasma/LookAndFeel",
    "KPlugin": {
        "Authors": [ { "Name": "Bezel lab" } ],
        "Description": "Throwaway Global Theme ($1) for verification runs",
        "Id": "$id",
        "License": "CC0-1.0",
        "Name": "Bezel V2 $2",
        "Version": "0.0.1"
    },
    "X-Plasma-APIVersion": "2"
}
J
  cat > "$d/contents/defaults" <<D
[kdeglobals][KDE]
widgetStyle=Breeze

[kdeglobals][General]
ColorScheme=$3

[kdeglobals][Icons]
Theme=$4

[plasmarc][Theme]
name=bezelv2

[Wallpaper]
Image=BezelV2

[kcminputrc][Mouse]
cursorTheme=breeze_cursors

[kwinrc][org.kde.kdecoration2]
library=org.kde.breeze
theme=Breeze

[ksplashrc][KSplash]
Theme=$id
D
  printf 'import QtQuick\nRectangle { color: "#1f1f1f"; property int stage }\n' > "$d/contents/splash/Splash.qml"
  cp /repo/v2/layout.js "$d/contents/layouts/org.kde.plasma.desktop-layout.js"
  magick -size 600x400 "xc:$5" -gravity center -fill "#ff7800" -pointsize 40 -annotate 0 "Bezel V2 $2" -strip "$d/contents/previews/preview.png"
}
lnf dark  Dark  BezelV2Dark  breeze-dark "#202020"
lnf light Light BezelV2Light breeze      "#f0f0f0"

mkdir -p "$OUT/desktoptheme/bezelv2/widgets"
cat > "$OUT/desktoptheme/bezelv2/metadata.json" <<J
{ "KPlugin": { "Id": "bezelv2", "Name": "Bezel V2", "Version": "0.0.1", "License": "CC0-1.0" }, "X-Plasma-API": "5.0" }
J
cp /repo/testpkgs/desktoptheme/bezeltest-min/widgets/panel-background.svg "$OUT/desktoptheme/bezelv2/widgets/"

W="$OUT/wallpapers/BezelV2"; mkdir -p "$W/contents/images" "$W/contents/images_dark"
printf '{ "KPlugin": { "Id": "BezelV2", "Name": "Bezel V2", "License": "CC0-1.0", "Authors": [ { "Name": "Bezel lab" } ] } }\n' > "$W/metadata.json"
for s in 1920x1200 1920x1080; do
  magick -size $s "xc:#c05a1a" -strip "$W/contents/images/$s.png"
  magick -size $s "xc:#2a1a10" -strip "$W/contents/images_dark/$s.png"
done
( cd "$OUT" && find . -type f | sort )
