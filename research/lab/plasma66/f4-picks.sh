#!/bin/bash
# wallpaper choice of the real plug-in, light and dark scheme, plus URL fragments.   rig.sh dbus-run-session -- /repo/plasma66/f4-picks.sh
. /repo/v2/lib.sh
[ -d /lab/wp ] || /repo/testpkgs/make-test-wallpapers.sh /lab/wp >/dev/null 2>&1
QML=$(command -v qml6 || echo /usr/lib/qt6/bin/qml)
for s in BreezeLight BreezeDark; do fresh f4; q plasma-apply-colorscheme BreezeClassic >/dev/null; q plasma-apply-colorscheme $s >/dev/null; echo "### scheme $s"
  timeout 60 "$QML" /repo/e4/pick.qml -- /lab/wp/BezelTest /lab/wp/BezelTestSvg /lab/wp/BezelTestOneSvg /usr/share/wallpapers/Next 2>&1 | grep -E -- '->|qml: ' | sed -E 's/\?[0-9]+$//'
  for f in dark light day-night; do echo "fragment #$f: $(timeout 30 "$QML" /repo/e4/pick.qml -- "file:///lab/wp/BezelTest/#$f" 2>&1 | grep -- '2880x1920 ->' | sed -E 's/\?[0-9]+$//')"; done
done
