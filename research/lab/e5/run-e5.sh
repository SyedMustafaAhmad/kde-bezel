#!/bin/bash
# E5 + E6 (+ E2b): packaging details and small CLI checks, all offscreen on a private bus.
# Run inside the rig:  rig.sh /repo/e5/run-e5.sh      -> /lab/e5/report.txt
set -u
OUT=/lab/e5; mkdir -p "$OUT"
export HOME=/lab/homes/e5-$$; mkdir -p "$HOME"
export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share XDG_CACHE_HOME=$HOME/.cache
mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME"
export QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1
W=$HOME/work; mkdir -p "$W"; cd "$HOME"
BASE=/repo/testpkgs/lookandfeel/org.example.bezeltest.dark
L=$XDG_DATA_HOME/plasma/look-and-feel
exec > "$OUT/report.txt" 2>&1
t() { echo; echo "### $*"; }
run() { echo "\$ $*"; timeout 40 dbus-run-session -- "$@" 2>&1 | grep -v -E 'xrdb|^$'; echo "[exit ${PIPESTATUS[0]}]"; }
tree() { (cd "$XDG_DATA_HOME" 2>/dev/null && find . -mindepth 1 \( -type f -o -type l \) | sort | sed 's/^/    /') ; }
mk() { cp -r "$BASE" "$W/$1"; }
jq_del() { python3 - "$1" "$2" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p))
for k in sys.argv[2].split(","):
    cur=d; parts=k.split(".")
    for x in parts[:-1]: cur=cur[x]
    cur.pop(parts[-1],None)
json.dump(d,open(p,"w"),indent=4)
PY
}
jq_set() { python3 - "$1" "$2" "$3" <<'PY'
import json,sys
p=sys.argv[1]; d=json.load(open(p)); cur=d; parts=sys.argv[2].split(".")
for x in parts[:-1]: cur=cur.setdefault(x,{})
cur[parts[-1]]=json.loads(sys.argv[3]); json.dump(d,open(p,"w"),indent=4)
PY
}

t "T1 metadata without KPackageStructure, type given with -t"
mk t1; jq_del "$W/t1/metadata.json" KPackageStructure; jq_set "$W/t1/metadata.json" KPlugin.Id '"org.example.bezeltest.t1"'
run kpackagetool6 -t Plasma/LookAndFeel -i "$W/t1"; tree

t "T2 no -t; metadata HAS KPackageStructure"
mk t2; jq_set "$W/t2/metadata.json" KPlugin.Id '"org.example.bezeltest.t2"'
run kpackagetool6 -i "$W/t2"; tree | grep -c t2; tree | grep t2 | head -2

t "T3 no -t; metadata has NO KPackageStructure"
mk t3; jq_del "$W/t3/metadata.json" KPackageStructure; jq_set "$W/t3/metadata.json" KPlugin.Id '"org.example.bezeltest.t3"'
run kpackagetool6 -i "$W/t3"; tree | grep t3 | head -2

t "T4 Id differs from the source directory name"
mk some-other-dirname; jq_set "$W/some-other-dirname/metadata.json" KPlugin.Id '"org.example.bezeltest.t4"'
run kpackagetool6 -t Plasma/LookAndFeel -i "$W/some-other-dirname"; ls "$L"

t "T5 no Id at all (directory name: t5-noid)"
mk t5-noid; jq_del "$W/t5-noid/metadata.json" KPlugin.Id
run kpackagetool6 -t Plasma/LookAndFeel -i "$W/t5-noid"; ls "$L"
run plasma-apply-lookandfeel --list

t "T6 X-KPackage-Dependencies pointing at a knsrc that does not exist"
mk t6; jq_set "$W/t6/metadata.json" KPlugin.Id '"org.example.bezeltest.t6"'; jq_set "$W/t6/metadata.json" X-KPackage-Dependencies '["kns://doesnotexist.knsrc/example.org/1"]'
run kpackagetool6 -t Plasma/LookAndFeel -i "$W/t6"; ls "$L"

t "T7 install the same package twice"
mk t7; jq_set "$W/t7/metadata.json" KPlugin.Id '"org.example.bezeltest.t7"'
run kpackagetool6 -t Plasma/LookAndFeel -i "$W/t7"
run kpackagetool6 -t Plasma/LookAndFeel -i "$W/t7"

t "T8 upgrade (-u) to a higher version that drops one file and adds another"
jq_set "$W/t7/metadata.json" KPlugin.Version '"0.0.2"'; mv "$W/t7/contents/splash" "$W/t7-splash-removed"; echo "new in 0.0.2" > "$W/t7/contents/NEWFILE"
run kpackagetool6 -t Plasma/LookAndFeel -u "$W/t7"
(cd "$L/org.example.bezeltest.t7" && find . -type f | sort | tr '\n' ' '); echo; grep Version "$L/org.example.bezeltest.t7/metadata.json"

t "T9 -u again with the SAME version, then -u with a LOWER version, then -i with a higher version"
run kpackagetool6 -t Plasma/LookAndFeel -u "$W/t7"
jq_set "$W/t7/metadata.json" KPlugin.Version '"0.0.1"'; run kpackagetool6 -t Plasma/LookAndFeel -u "$W/t7"; grep Version "$L/org.example.bezeltest.t7/metadata.json"
jq_set "$W/t7/metadata.json" KPlugin.Version '"0.0.3"'; run kpackagetool6 -t Plasma/LookAndFeel -i "$W/t7"; grep Version "$L/org.example.bezeltest.t7/metadata.json"

t "T10 -u for a package that is not installed yet"
mk t10; jq_set "$W/t10/metadata.json" KPlugin.Id '"org.example.bezeltest.t10"'
run kpackagetool6 -t Plasma/LookAndFeel -u "$W/t10"; ls "$L"

t "T11 --show and --list"
run kpackagetool6 -t Plasma/LookAndFeel --show org.example.bezeltest.t7
run kpackagetool6 -t Plasma/LookAndFeel --list

t "T12 remove, then remove again"
run kpackagetool6 -t Plasma/LookAndFeel -r org.example.bezeltest.t7
run kpackagetool6 -t Plasma/LookAndFeel -r org.example.bezeltest.t7
ls "$L"

t "T13 plain copy: listed? removable with -r?"
cp -r "$BASE" "$L/org.example.bezeltest.dark"
run kpackagetool6 -t Plasma/LookAndFeel --list
run kpackagetool6 -t Plasma/LookAndFeel -r org.example.bezeltest.dark
ls "$L"

t "T14 Plasma/Theme: minimal style (metadata.json + one SVG)"
run kpackagetool6 -t Plasma/Theme -i /repo/testpkgs/desktoptheme/bezeltest-min
tree | grep desktoptheme
run plasma-apply-desktoptheme --list-themes
run plasma-apply-desktoptheme bezeltest-min
cat "$XDG_CONFIG_HOME/plasmarc" 2>/dev/null
run /usr/lib/qt6/bin/qml /repo/e6/svgfallback.qml
run plasma-apply-desktoptheme no-such-style
run kpackagetool6 -t Plasma/Theme --list

t "T15 Wallpaper/Images via kpackagetool6"
run kpackagetool6 -t Wallpaper/Images -i /lab/wp/BezelTest
tree | grep -i -E 'wallpapers' | head -3
run kpackagetool6 -t Wallpaper/Images --list

t "T16 KWin/Aurorae via kpackagetool6 (theme has metadata.desktop only), then plain copy"
run kpackagetool6 -t KWin/Aurorae -i /repo/testpkgs/aurorae/BezelTestDeco
tree | grep -i aurorae
mkdir -p "$XDG_DATA_HOME/aurorae/themes"; cp -r /repo/testpkgs/aurorae/BezelTestDeco "$XDG_DATA_HOME/aurorae/themes/" 2>/dev/null
tree | grep -i aurorae

t "T17 which kwinrc values select an Aurorae theme (kwin-applywindowdecoration)"
run /usr/lib/kwin-applywindowdecoration --help
run /usr/lib/kwin-applywindowdecoration no-such-theme
run /usr/lib/kwin-applywindowdecoration __aurorae__svg__BezelTestDeco
cat "$XDG_CONFIG_HOME/kwinrc" 2>/dev/null
run /usr/lib/kwin-applywindowdecoration "$XDG_DATA_HOME/aurorae/themes/BezelTestDeco"
run /usr/lib/kwin-applywindowdecoration Breeze
cat "$XDG_CONFIG_HOME/kwinrc" 2>/dev/null

t "T18 colour scheme installed by the user + accent colour option"
mkdir -p "$XDG_DATA_HOME/color-schemes"; cp /repo/testpkgs/color-schemes/BezelTestUser.colors "$XDG_DATA_HOME/color-schemes/"
run plasma-apply-colorscheme --list-schemes
cp "$XDG_CONFIG_HOME/kdeglobals" "$OUT/kdeglobals.before-scheme" 2>/dev/null || : > "$OUT/kdeglobals.before-scheme"
run plasma-apply-colorscheme BezelTestUser
diff "$OUT/kdeglobals.before-scheme" "$XDG_CONFIG_HOME/kdeglobals" | grep -E '^[<>] (\[|ColorScheme|Accent|LastUsed|Name|BackgroundNormal=0,200|DecorationFocus)' | sort | uniq -c | head -30
cp "$XDG_CONFIG_HOME/kdeglobals" "$OUT/kdeglobals.after-scheme"
run plasma-apply-colorscheme --accent-color '#ff7800' BezelTestUser
run plasma-apply-colorscheme --accent-color '#ff7800'
diff "$OUT/kdeglobals.after-scheme" "$XDG_CONFIG_HOME/kdeglobals" | head -40
cp "$XDG_CONFIG_HOME/kdeglobals" "$OUT/kdeglobals.after-accent"
run plasma-apply-colorscheme BreezeDark
grep -E '^(AccentColor|ColorScheme|LastUsedCustomAccentColor|accentColorFromWallpaper)' "$XDG_CONFIG_HOME/kdeglobals"; grep -A3 '^\[Colors:Selection\]' "$XDG_CONFIG_HOME/kdeglobals" | head -4
run plasma-apply-colorscheme /some/path/BezelTestUser.colors
run plasma-apply-colorscheme NoSuchScheme
run plasma-apply-colorscheme --list-schemes

t "T19 kwriteconfig6 with and without --notify (signals seen on the session bus)"
cat > "$W/notify.sh" <<'SH'
dbus-monitor --session "type='signal'" > "$1" 2>&1 &
MON=$!; sleep 0.7
echo "MARK plain" >> "$1"
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled --type bool true
sleep 0.5; echo "MARK notify" >> "$1"
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled --type bool --notify false
sleep 0.5; echo "MARK notify-kdeglobals" >> "$1"
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 0.5
sleep 0.5; echo "MARK delete" >> "$1"
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --delete --notify ''
sleep 0.5; kill $MON
SH
dbus-run-session -- bash "$W/notify.sh" "$OUT/notify.log"
awk '/^MARK/{print; next} /^signal/{print "   " $0} /string|array|dict|byte/{print "      " $0}' "$OUT/notify.log" | grep -v -E 'NameAcquired|NameLost|NameOwnerChanged' | cut -c1-200 | head -60
cat "$XDG_CONFIG_HOME/kwinrc"; grep -A4 '^\[KDE\]' "$XDG_CONFIG_HOME/kdeglobals"

t "T20 (E2b) user overrides present before the Global Theme is applied"
export XDG_CONFIG_HOME=$HOME/.config-t20 XDG_DATA_HOME=$HOME/.local-t20/share
L=$XDG_DATA_HOME/plasma/look-and-feel
mkdir -p "$XDG_CONFIG_HOME" "$L"; cp -r "$BASE" "$L/"
kwriteconfig6 --file kdeglobals --group General --key font "DejaVu Sans,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key ColorScheme "BreezeClassic"
kwriteconfig6 --file kdeglobals --group Icons --key Theme "breeze"
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle "Breeze"
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor "2"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize "Huge"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft "M"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "SomethingElse"
kwriteconfig6 --file kwinrc --group TabBox --key LayoutName "compact"
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled --type bool false
kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme "breeze_cursors"
kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize "48"
kwriteconfig6 --file plasmarc --group Theme --key name "breeze-light"
kwriteconfig6 --file ksplashrc --group KSplash --key Theme "None"
kwriteconfig6 --file ksplashrc --group KSplash --key Engine "none"
echo "--- user files BEFORE"; for f in kdeglobals kwinrc kcminputrc plasmarc ksplashrc; do echo "@@ $f"; grep -v '^$' "$XDG_CONFIG_HOME/$f"; done
run plasma-apply-lookandfeel -a org.example.bezeltest.dark
echo "--- user files AFTER apply (no --resetLayout)"; for f in kdeglobals kwinrc kcminputrc plasmarc ksplashrc; do echo "@@ $f"; grep -v -E '^$|^(Background|Foreground|Decoration)|^Color(Amount|Effect)?=|^Contrast|^Intensity|^ChangeSelection|^Enable=|^(in)?active(Background|Blend|Foreground)' "$XDG_CONFIG_HOME/$f" 2>/dev/null; done
run plasma-apply-lookandfeel -a org.example.bezeltest.dark --resetLayout
echo "--- kwinrc AFTER apply with --resetLayout"; grep -v '^$' "$XDG_CONFIG_HOME/kwinrc"
