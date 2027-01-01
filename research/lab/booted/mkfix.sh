#!/bin/bash
# mkfix.sh DATADIR - throwaway test fixtures (crude colours and shapes, NOT product material), written into a data directory.
#   Global Themes org.example.booted.{dark,light}; schemes BootedTest{Dark,Light}; Plasma Styles bootedtest-{dark,light}
#   (design point 3: one style per variant, wallpaper named in plasmarc, no [Wallpaper] in the Global Theme); wallpaper BootedTest.
# ACCENT=r,g,b changes the accent (used to fake an update); EXTRA_DEFAULTS=text is appended to contents/defaults.
set -eu
OUT=${1:?usage: mkfix.sh DATADIR}; A=${ACCENT:-255,0,255}
mkdir -p "$OUT/color-schemes" "$OUT/plasma/look-and-feel" "$OUT/plasma/desktoptheme" "$OUT/wallpapers"
one() { # variant Variant stock-scheme icons
  sed -e '/^Name\[/d' -e "s/61,174,233/$A/g" -e "s/^ColorScheme=.*/ColorScheme=BootedTest$2/" -e "s/^Name=.*/Name=Booted Test $2/" \
    "/usr/share/color-schemes/$3.colors" > "$OUT/color-schemes/BootedTest$2.colors"
  local d="$OUT/plasma/look-and-feel/org.example.booted.$1" s="$OUT/plasma/desktoptheme/bootedtest-$1"
  mkdir -p "$d/contents/splash" "$s/widgets"
  printf '{ "KPackageStructure": "Plasma/LookAndFeel", "KPlugin": { "Id": "org.example.booted.%s", "Name": "Booted Test %s", "Description": "Test material", "Version": "0.0.1", "License": "CC0-1.0", "Authors": [ { "Name": "Test lab" } ] }, "X-Plasma-APIVersion": "2" }\n' "$1" "$2" > "$d/metadata.json"
  printf '[kdeglobals][KDE]\nwidgetStyle=Breeze\n\n[kdeglobals][General]\nColorScheme=BootedTest%s\n\n[kdeglobals][Icons]\nTheme=%s\n\n[plasmarc][Theme]\nname=bootedtest-%s\n\n[kcminputrc][Mouse]\ncursorTheme=breeze_cursors\n\n[kwinrc][org.kde.kdecoration2]\nlibrary=org.kde.breeze\ntheme=Breeze\n\n[ksplashrc][KSplash]\nTheme=org.example.booted.%s\n%s' "$2" "$4" "$1" "$1" "${EXTRA_DEFAULTS:-}" > "$d/contents/defaults"
  printf 'import QtQuick\nRectangle { color: "gray"; property int stage }\n' > "$d/contents/splash/Splash.qml"
  printf '{ "KPlugin": { "Id": "bootedtest-%s", "Name": "Booted Test %s", "Version": "0.0.1", "License": "CC0-1.0" }, "X-Plasma-API": "5.0" }\n' "$1" "$2" > "$s/metadata.json"
  printf '[Wallpaper]\ndefaultWallpaperTheme=BootedTest\ndefaultFileSuffix=.png\ndefaultWidth=1920\ndefaultHeight=1200\n' > "$s/plasmarc"
  cp /repo/testpkgs/desktoptheme/bezeltest-min/widgets/panel-background.svg "$s/widgets/"
}
one dark Dark BreezeDark breeze-dark
one light Light BreezeLight breeze
W="$OUT/wallpapers/BootedTest"; mkdir -p "$W/contents/images" "$W/contents/images_dark"
printf '{ "KPlugin": { "Id": "BootedTest", "Name": "Booted Test", "License": "CC0-1.0" } }\n' > "$W/metadata.json"
magick -size 1920x1200 xc:#ffcc00 -strip "$W/contents/images/1920x1200.png"
magick -size 1920x1200 xc:#332200 -strip "$W/contents/images_dark/1920x1200.png"
