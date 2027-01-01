#!/bin/bash
# E1: dump installed layouts and tool help texts from the rig. Run inside the rig:  rig.sh /repo/e1/collect-e1.sh
O=/lab/e1; mkdir -p $O; cd /
{
  pacman -Q plasma-workspace plasma-desktop kwin libplasma kpackage kconfig kcolorscheme ksvg breeze breeze-icons breeze-gtk aurorae qt6-base qt6-declarative mesa sddm sddm-kcm plasma-login-manager spectacle kscreen libkscreen plasma-sdk kde-cli-tools union knighttime plasma-integration kdecoration kscreenlocker kde-gtk-config plymouth breeze-plymouth plymouth-kcm ocean-sound-theme qqc2-breeze-style konsole 2>&1
  echo; plasmashell --version; kwin_wayland --version; kpackagetool6 --version; kf6-config --version 2>/dev/null | head -3
} > $O/versions.txt 2>&1
export QT_QPA_PLATFORM=offscreen
{
  for t in kpackagetool6 plasma-apply-lookandfeel plasma-apply-colorscheme plasma-apply-desktoptheme plasma-apply-cursortheme plasma-apply-wallpaperimage kwriteconfig6 kreadconfig6 kscreen-doctor; do
    echo "===== $t --help ====="; $t --help 2>&1; echo
  done
} > $O/help.txt
{ echo "===== kpackagetool6 --list-types ====="; kpackagetool6 --list-types 2>&1
  echo "===== plasma-apply-lookandfeel --list ====="; plasma-apply-lookandfeel --list 2>&1
  echo "===== plasma-apply-colorscheme --list-schemes ====="; plasma-apply-colorscheme --list-schemes 2>&1
  echo "===== plasma-apply-desktoptheme --list-themes ====="; plasma-apply-desktoptheme --list-themes 2>&1
  echo "===== plasma-apply-cursortheme --list-themes ====="; plasma-apply-cursortheme --list-themes 2>&1
  echo "===== ls /usr/bin/plasma-apply-* and friends ====="; ls /usr/bin/plasma-apply-* /usr/bin/*lookandfeel* /usr/lib/kwin-applywindowdecoration /usr/lib/plasma-changeicons /usr/bin/kwin-applywindowdecoration /usr/lib/kf6/* 2>/dev/null
  echo "===== kpackagetool6 -t Plasma/LookAndFeel --list -g ====="; kpackagetool6 -t Plasma/LookAndFeel --list -g 2>&1
  echo "===== kpackagetool6 -t Plasma/Theme --list -g ====="; kpackagetool6 -t Plasma/Theme --list -g 2>&1
  echo "===== kpackagetool6 -t Plasma/Wallpaper --list -g ====="; kpackagetool6 -t Plasma/Wallpaper --list -g 2>&1
  echo "===== kpackagetool6 -t Plasma/LayoutTemplate --list -g ====="; kpackagetool6 -t Plasma/LayoutTemplate --list -g 2>&1
  echo "===== kpackagetool6 -t Wallpaper/Images --list -g ====="; kpackagetool6 -t Wallpaper/Images --list -g 2>&1
} > $O/lists.txt
{
  for d in /usr/share/plasma/look-and-feel /usr/share/plasma/desktoptheme /usr/share/plasma/layout-templates /usr/share/plasma/shells /usr/share/color-schemes /usr/share/wallpapers /usr/share/sddm/themes /usr/share/aurorae /usr/share/kwin/decorations /usr/share/plasma/wallpapers /usr/share/plasma-login-manager /usr/share/plasma/login-manager /usr/share/plymouth/themes /usr/share/konsole /usr/share/kstyle /usr/share/themes /usr/share/sounds /usr/share/kwin /usr/share/kwin-wayland /usr/share/knsrcfiles /usr/share/kpackage /usr/lib/qt6/plugins/kf6/packagestructure /usr/lib/qt6/plugins/org.kde.kdecoration3 /usr/lib/qt6/plugins/org.kde.kdecoration2 /usr/lib/qt6/plugins/org.kde.kdecoration3.kcm /usr/lib/qt6/plugins/styles /usr/lib/qt6/plugins/kstyle_config /usr/lib/qt6/plugins/platformthemes; do
    echo "===== find $d ====="
    if [ -d "$d" ]; then find "$d" -maxdepth 6 \( -type f -o -type l \) -printf '%p\t%s\n' | sort | head -700; else echo "(absent)"; fi
  done
  echo "===== /usr/share/icons (top level) ====="; ls -la /usr/share/icons
} > $O/trees.txt
{
  for f in /usr/share/plasma/look-and-feel/*/contents/defaults /usr/share/plasma/look-and-feel/*/contents/layouts/* /usr/share/plasma/desktoptheme/*/plasmarc /usr/share/plasma/desktoptheme/*/colors /usr/share/color-schemes/BreezeDark.colors /usr/share/wallpapers/Next/metadata.json /usr/share/sddm/themes/breeze/theme.conf /usr/share/sddm/themes/breeze/metadata.desktop /usr/share/plasma/layout-templates/*/contents/layout.js /usr/share/aurorae/themes/*/*rc; do
    [ -e "$f" ] || continue; echo "===== $f ====="; cat "$f"; echo
  done
  for f in /usr/share/plasma/look-and-feel/*/metadata.json /usr/share/plasma/desktoptheme/*/metadata.json /usr/share/plasma/layout-templates/*/metadata.json /usr/share/plasma/shells/*/metadata.json; do
    echo "===== $f (translations stripped) ====="; grep -v -E '^\s*"(Name|Description|Keywords)\[' "$f"; echo
  done
  echo "===== /usr/share/icons/breeze/index.theme (head) ====="; grep -v -E '^(Name|Comment)\[' /usr/share/icons/breeze/index.theme | head -60
  echo "===== /usr/share/icons/breeze-dark/index.theme (head) ====="; grep -v -E '^(Name|Comment)\[' /usr/share/icons/breeze-dark/index.theme | head -20
  echo "===== /usr/share/icons/breeze_cursors/index.theme ====="; grep -v -E '^(Name|Comment)\[' /usr/share/icons/breeze_cursors/index.theme
} > $O/contents.txt
wc -l $O/*.txt
