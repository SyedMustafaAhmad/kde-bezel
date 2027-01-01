#!/bin/bash
# scene-titlebar.sh - the stock Breeze title bar under many settings (live, one window); crops tb-NN-*.png
. /repo/visual/lib.sh
B() { kwriteconfig6 --file breezerc --group "$1" --key "$2" -- "$3"; }; KG() { kwriteconfig6 --file kdeglobals --group "$1" --key "$2" --notify -- "$3"; }
reload() { dbus-send --session --type=signal /KWin org.kde.KWin.reloadConfig; sleep 2.5; }
P() { awk "BEGIN{print int(($1)*$RIG_SCALE)}"; }
c() { reload; shot tmp; magick "$OUT/tmp.png" -crop "$(P 560)x$(P 150)+$(P 60)+$(P 70)" +repage "$OUT/tb-$1.png"; }
hdr() { # colour of the header area and of the title bar: BG FG
  for g in Colors:Header "Colors:Header Inactive"; do set -- "$1" "$2"; done
  KG Colors:Header BackgroundNormal "$1"; KG Colors:Header ForegroundNormal "$2"; KG WM activeBackground "$1"; KG WM activeForeground "$2"
  dbus-send --session --type=signal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:0 int32:0; sleep 1.5; }
settle 6; app dolphin dolphin --new-window "$HOME"; sleep 6; win_place dolphin 90 100 500 320; win_activate dolphin; sleep 1
c 01-stock
B Windeco ButtonSize ButtonLarge; c 02-buttons-large; B Windeco ButtonSize ButtonSmall; c 03-buttons-small; B Windeco ButtonSize ButtonDefault
B Windeco TitleAlignment AlignLeft; c 04-title-left; B Windeco TitleAlignment AlignCenterFullWidth
B Common ShadowSize ShadowVeryLarge; c 05-shadow-verylarge; B Common ShadowSize ShadowSmall; c 06-shadow-small; B Common ShadowSize ShadowLarge; B Common ShadowStrength 100; c 07-shadow-strength-100; B Common ShadowStrength 255
B Common OutlineEnabled false; c 08-no-outline; B Common OutlineEnabled true
KG KDE frameContrast 0.6; c 09-framecontrast-0.6; KG KDE frameContrast 0.2
B Common RoundedCorners false; c 10-square; B Common RoundedCorners true
B Common OutlineCloseButton true; c 11-outline-close
B Windeco DrawBackgroundGradient true; c 12-gradient; B Windeco DrawBackgroundGradient false
hdr 60,20,90 255,220,120; c 13-header-colour
B Windeco TitleAlignment AlignLeft; B Windeco ButtonSize ButtonLarge; B Common ShadowSize ShadowVeryLarge; KG KDE frameContrast 0.5; kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false; kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize Tiny; kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft XIA;  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight ""
c 14-all-combined; rm "$OUT/tmp.png"
