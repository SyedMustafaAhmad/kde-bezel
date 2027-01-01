#!/bin/bash
# E2: Global Theme apply semantics WITHOUT a running shell (offscreen QPA, private session bus).
# Run inside the rig:   rig.sh /repo/e2/run-e2.sh kpackagetool|copy|targz|broken
# Results land in /lab/e2/<variant>/ : NN-name/ snapshots of ~/.config and ~/.local/share, *.log, *.diff
set -u
V=${1:-kpackagetool}
ID=org.example.bezeltest.dark
SRCPKG=/repo/testpkgs/lookandfeel/$ID
OUT=/lab/e2/$V
export HOME=/lab/homes/e2-$V
rm -rf "$HOME" "$OUT"; mkdir -p "$HOME" "$OUT"
export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share XDG_CACHE_HOME=$HOME/.cache
mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME"
export QT_QPA_PLATFORM=offscreen
cd "$HOME"

snap() { mkdir -p "$OUT/$1"; cp -a "$HOME/.config" "$OUT/$1/config"; cp -a "$HOME/.local/share" "$OUT/$1/data"; }
delta() { # from to
  diff -ruN "$OUT/$1/config" "$OUT/$2/config" > "$OUT/$1--$2.config.diff"
  (cd "$OUT/$2/data" && find . -type f | sort) > "$OUT/$2.datafiles.txt"
  diff -ruN "$OUT/$1/data" "$OUT/$2/data" -x '*.png' -x '*.jpg' | grep -v '^Binary' > "$OUT/$1--$2.data.diff"
}
run() { # label cmd...
  local l=$1; shift
  echo "\$ $*" > "$OUT/$l.log"
  dbus-run-session -- "$@" >> "$OUT/$l.log" 2>&1
  echo "[exit $?]" >> "$OUT/$l.log"
}

snap 00-fresh
case "$V" in
  kpackagetool)
    run 01-install kpackagetool6 -t Plasma/LookAndFeel -i "$SRCPKG" ;;
  copy)
    mkdir -p "$XDG_DATA_HOME/plasma/look-and-feel"
    cp -r "$SRCPKG" "$XDG_DATA_HOME/plasma/look-and-feel/$ID"
    echo "cp -r (plain copy)" > "$OUT/01-install.log" ;;
  targz)
    tar -C "$(dirname "$SRCPKG")" -czf "$HOME/$ID.tar.gz" "$ID"
    run 01-install kpackagetool6 -t Plasma/LookAndFeel -i "$HOME/$ID.tar.gz" ;;
  broken)
    ID=org.example.bezeltest.broken
    B=$HOME/src/$ID; mkdir -p "$HOME/src"; cp -r "$SRCPKG" "$B"; rm -f "$B/contents/colors"
    sed -i "s/org.example.bezeltest.dark/$ID/; s/Bezel Test Dark/Bezel Test Broken/" "$B/metadata.json"
    sed -i -e 's/^widgetStyle=.*/widgetStyle=NoSuchStyle/' -e 's/^ColorScheme=.*/ColorScheme=NoSuchScheme/' \
           -e 's/^Theme=breeze-dark/Theme=no-such-icons/' -e 's/^name=.*/name=no-such-plasma-style/' \
           -e 's/^cursorTheme=.*/cursorTheme=no-such-cursors/' -e 's/^library=.*/library=org.kde.nosuchdeco/' \
           -e 's/^theme=.*/theme=NoSuchDeco/' -e 's/^LayoutName=.*/LayoutName=no_such_switcher/' \
           -e 's/^Theme=org.example.*/Theme=no.such.splash/' -e 's/^Image=BezelTest/Image=NoSuchWallpaper/' "$B/contents/defaults"
    run 01-install kpackagetool6 -t Plasma/LookAndFeel -i "$B" ;;
esac
snap 01-installed;      delta 00-fresh 01-installed
run 02-list plasma-apply-lookandfeel --list
run 02-apply plasma-apply-lookandfeel -a "$ID"
snap 02-applied;        delta 01-installed 02-applied
run 03-apply-reset plasma-apply-lookandfeel -a "$ID" --resetLayout
snap 03-applied-reset;  delta 02-applied 03-applied-reset
run 04-breeze plasma-apply-lookandfeel -a org.kde.breeze.desktop
snap 04-breeze;         delta 03-applied-reset 04-breeze
run 05-breeze-reset plasma-apply-lookandfeel -a org.kde.breeze.desktop --resetLayout
snap 05-breeze-reset;   delta 04-breeze 05-breeze-reset
diff -ruN "$OUT/00-fresh/config" "$OUT/05-breeze-reset/config" > "$OUT/00-fresh--05-breeze-reset.config.diff"
run 06-reapply plasma-apply-lookandfeel -a "$ID" --resetLayout
snap 06-reapplied;      delta 05-breeze-reset 06-reapplied
( cd "$OUT" && wc -l *.diff *.log | sed 's/^/  /' )
