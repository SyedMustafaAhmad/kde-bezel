#!/bin/bash
# mkpairs.sh - inside the rig, as root: builds every fixture home used in D-visual-rig.md under /lab/fix
#  pair = wallpaper named only in plasmarc (route A); pair3 = each Global Theme names its own package of links (route B);
#  stripes = pair3 with a striped wallpaper; full = stripes plus every single widget file; sharp; deco; union
set -e; cd /lab; mkdir -p fix; cd fix; P=/repo/visual; python $P/mkfix.py /lab/fix
cp -r pair pair3; S=pair3/.local/share; W=$S/wallpapers
for v in Dark Light; do l=${v,,}
  printf '\n[Wallpaper]\nImage=VisTestWall%s\n' $v >> $S/plasma/look-and-feel/org.example.vistest.$l/contents/defaults
  sed -i '/Wallpaper/,$d' $S/plasma/desktoptheme/vistest-$l/plasmarc
  mkdir -p $W/VisTestWall$v; sed "s/VisTestWall/VisTestWall$v/g" $W/VisTestWall/metadata.json > $W/VisTestWall$v/metadata.json
  for d in images images_dark; do mkdir -p $W/VisTestWall$v/contents/$d; for f in $W/VisTestWall/contents/$d/*; do ln -s ../../../VisTestWall/contents/$d/$(basename $f) $W/VisTestWall$v/contents/$d/; done; done
done
cp -r pair3 stripes; python $P/stripes.py /lab/fix/stripes; cp -r stripes full
for v in dark light; do python $P/stylegen.py full/.local/share/plasma/desktoptheme/vistest-$v all; done
mkdir -p sharp/.local/share/wallpapers; python $P/mkwall.py sharp/.local/share/wallpapers
mkdir -p deco/.config; python $P/mkdeco.py /lab/fix/deco; cp -r deco union
printf '[org.kde.kdecoration2]\nlibrary=org.kde.kwin.aurorae.v2\ntheme=__aurorae__svg__VisDeco\n' > deco/.config/kwinrc
printf '[KDE]\nwidgetStyle=Union\nunionStyle=vistest\n' > union/.config/kdeglobals
chown -R 1000:1000 /lab/fix; ls /lab/fix
