#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs the whole life of Bezel inside a running Plasma session (see tests/README.md) and checks every step.
#   session-test.sh REPO_DIR fresh|custom|vendor|auto
# "custom" starts from a desktop with its own icons, style, colours, accent, wallpaper, panel and pair of themes.
REPO=$1 KIND=${2:-fresh}; B=$HOME/.local/bin/bezel; C=$HOME/.config; fails=0
ok() { echo "  ok    $1"; }; bad() { echo "  FAIL  $1"; fails=$((fails + 1)); }
check() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1: expected '$2', got '$3'"; fi; }
k() { kreadconfig6 --file "$1" --group "$2" --key "$3"; }
js() { busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1" | sed 's/^s "//;s/\\n//g;s/"$//'; }
dump() { # every setting that matters, in a stable order (not the colour-derived keys Plasma itself writes with any theme)
    for f in kdeglobals kwinrc plasmarc kcminputrc ksplashrc breezerc konsolerc kscreenlockerrc; do [ -f "$C/$f" ] && awk -v f="$f" '/^\[/{g=$0;next} /=/{print f g $0}' "$C/$f"; done | grep -v -E 'ColorSchemeHash|\[KDE\](contrast|frameContrast)=|\[\$Version\]|KFileDialog|\[Tiling\]|LookAndFeelPackage=org.kde.breeze.desktop$|^(kdeglobals\[(Colors|ColorEffects|WM))' | sort
    js 'desktops().forEach(function(d){d.currentConfigGroup=["Wallpaper",d.wallpaperPlugin,"General"];print("desktop "+d.wallpaperPlugin+" "+d.readConfig("Image","")+";")}); panels().forEach(function(p){print("panel "+p.location+" "+p.height+" "+p.widgets().map(function(w){return w.type}).join(",")+";")})' | tr ';' '\n'
}
unset XDG_CURRENT_DESKTOP; sleep 3
if [ "$KIND" = custom ]; then
    convert -size 64x64 xc:navy "$HOME/mine.png" 2>/dev/null || magick -size 64x64 xc:navy "$HOME/mine.png"
    kwriteconfig6 --file kdeglobals --group Icons --key Theme --notify hicolor
    kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle --notify Fusion
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme --notify Breeze_Light
    kwriteconfig6 --file ksplashrc --group KSplash --key Engine none
    kwriteconfig6 --file ksplashrc --group KSplash --key Theme None
    kwriteconfig6 --file kdeglobals --group General --key AccentColor --notify 146,110,228
    kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 0
    kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel --notify org.kde.breezetwilight.desktop
    plasma-apply-colorscheme BreezeDark >/dev/null; kwriteconfig6 --file kdeglobals --group Colors:View --key BackgroundNormal 1,2,3
    js "desktops()[0].wallpaperPlugin='org.kde.image'; var d=desktops()[0]; d.currentConfigGroup=['Wallpaper','org.kde.image','General']; d.writeConfig('Image','file://$HOME/mine.png'); panels()[0].location='top'" >/dev/null
fi
if [ "$KIND" = vendor ]; then    # a distribution that presets an animation speed and a lock screen picture
    mkdir -p "$HOME/vendor"; printf '[KDE]\nAnimationDurationFactor=0.25\n' > "$HOME/vendor/kdeglobals"
    printf '[Greeter][Wallpaper][org.kde.image][General]\nImage=/usr/share/backgrounds/vendor.png\n' > "$HOME/vendor/kscreenlockerrc"
    export XDG_CONFIG_DIRS=$XDG_CONFIG_DIRS:$HOME/vendor
fi
[ "$KIND" = auto ] && { kwriteconfig6 --file kdeglobals --group KDE --key AutomaticLookAndFeel --type bool --notify true; sleep 7; }   # night schedule on
sleep 2; dump > /tmp/before; start=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop)

echo "install"; sh "$REPO/install.sh" --no-open > /tmp/log 2>&1 || bad "installer failed: $(cat /tmp/log)"; cat /tmp/log | sed 's/^/        /'
[ "$KIND" = auto ] && sleep 7
check "active theme unchanged" "$start" "$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop)"
if [ "$KIND" = auto ]; then
    echo "choose both in the two boxes of System Settings"
    for v in Light:light Dark:dark; do kwriteconfig6 --file kdeglobals --group KDE --key Default${v%:*}LookAndFeel --notify bezel.${v#*:}; done; sleep 9; "$B" sync
    case "$(k kdeglobals KDE LookAndFeelPackage)" in bezel.*) ok "the schedule applied Bezel" ;; *) bad "the schedule did not apply Bezel" ;; esac
    check "extras" 0.75 "$(k kdeglobals KDE AnimationDurationFactor)"; check "schedule still on" true "$(k kdeglobals KDE AutomaticLookAndFeel)"
    "$B" uninstall | sed 's/^/        /'; sleep 8; dump > /tmp/after
    if diff /tmp/before /tmp/after > /tmp/diff; then ok "every setting is back"; else bad "settings differ:"; sed 's/^/        /' /tmp/diff; fi
    echo "$KIND: $fails failure(s)"; exit $fails
fi
check "dark mode switch leads to Bezel" bezel.dark "$(k kdeglobals KDE DefaultDarkLookAndFeel)"
n=$(plasma-apply-lookandfeel --list 2>/dev/null | grep -c '^bezel'); check "both themes listed" 2 "$n"

echo "pick Bezel Dark the way System Settings does"; plasma-apply-lookandfeel -a bezel.dark --keep-auto >/dev/null 2>&1; "$B" sync; sleep 2
check "theme" bezel.dark "$(k kdeglobals KDE LookAndFeelPackage)"; check "plasma style" bezel-dark "$(k plasmarc Theme name)"
if [ "$KIND" = custom ]; then
    check "reduced motion kept" 0 "$(k kdeglobals KDE AnimationDurationFactor)"
    case "$(js "var d=desktops()[0]; d.currentConfigGroup=['Wallpaper','org.kde.image','General']; print(d.readConfig('Image'))")" in *mine.png*) ok "own wallpaper kept" ;; *) bad "own wallpaper lost" ;; esac
    check "own accent kept" 146,110,228 "$(k kdeglobals General AccentColor)"
elif [ "$KIND" = vendor ]; then
    check "vendor's animation speed kept" 0.25 "$(k kdeglobals KDE AnimationDurationFactor)"
    case "$(kreadconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image)" in *wallpapers/Bezel*) ok "lock screen follows" ;; *) bad "lock screen does not follow" ;; esac
else
    check "animation speed" 0.75 "$(k kdeglobals KDE AnimationDurationFactor)"
    check "orange selection" 255,116,71 "$(k kdeglobals Colors:Selection BackgroundNormal)"
    check "konsole" "Bezel Dark.profile" "$(k konsolerc 'Desktop Entry' DefaultProfile)"
    case "$(js "var d=desktops()[0]; d.currentConfigGroup=['Wallpaper','org.kde.image','General']; print(d.readConfig('Image'))")" in *wallpapers/Bezel*) ok "wallpaper" ;; *) bad "wallpaper not set" ;; esac
    check "launcher" bezel-launcher "$(js "panels()[0].widgets().forEach(function(w){if(w.type=='org.kde.plasma.kickoff'){w.currentConfigGroup=['General'];print(w.readConfig('icon'))}})")"
fi
[ -n "${OUT:-}" ] && . /repo/visual/lib.sh && shot "$KIND-dark"

echo "switch to light, then back, as the dark mode switch does"; plasma-apply-lookandfeel -a bezel.light >/dev/null 2>&1; "$B" sync; sleep 1
check "theme" bezel.light "$(k kdeglobals KDE LookAndFeelPackage)"
[ "$KIND" = fresh ] && check "konsole follows" "Bezel Light.profile" "$(k konsolerc 'Desktop Entry' DefaultProfile)"
echo "swap the bezel"; "$B" accent lavender; sleep 1
if [ "$KIND" = fresh ]; then check "lavender selection" 189,167,240 "$(k kdeglobals Colors:Selection BackgroundNormal)"; fi
check "wallpaper recoloured" 0 "$(grep -l ff7447 "$HOME"/.local/share/wallpapers/Bezel/contents/*/*.svg | wc -l)"
"$B" dark >/dev/null; [ "$KIND" = fresh ] && check "colour survives the switch" 189,167,240 "$(k kdeglobals Colors:Selection BackgroundNormal)"
echo "panel"; "$B" layout on; sleep 3
js 'panels().forEach(function(p){print(p.location+":"+p.widgets().length+" ")})' | sed 's/^/        /'; echo; "$B" layout off; for i in $(seq 40); do busctl --user status org.kde.plasmashell >/dev/null 2>&1 && break; sleep 0.3; done; sleep 4
echo "install again over itself"; sh "$REPO/install.sh" --no-open >/dev/null 2>&1; check "colour kept" lavender "$(cat "$HOME/.local/share/bezel/accent")"; "$B" doctor | tail -2 | sed 's/^/        /'
echo "leave: pick Breeze Dark"; [ "$KIND" = fresh ] && { plasma-apply-lookandfeel -a org.kde.breezedark.desktop --keep-auto >/dev/null 2>&1; "$B" sync; check "extras reverted" "" "$(k kdeglobals KDE AnimationDurationFactor)$(k konsolerc 'Desktop Entry' DefaultProfile)"; plasma-apply-lookandfeel -a org.kde.breeze.desktop --keep-auto >/dev/null 2>&1; "$B" sync; "$B" light >/dev/null; }
[ "$KIND" = vendor ] && { "$B" uninstall >/dev/null; case "$(kreadconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image)" in *vendor.png) ok "vendor's lock screen picture back" ;; *) bad "vendor's picture lost" ;; esac; sh "$REPO/install.sh" --no-open >/dev/null 2>&1; }
echo "uninstall"; "$B" uninstall | sed 's/^/        /'; for i in $(seq 40); do busctl --user status org.kde.plasmashell >/dev/null 2>&1 && break; sleep 0.3; done; sleep 3; dump > /tmp/after
if diff /tmp/before /tmp/after > /tmp/diff; then ok "every setting is back"; else bad "settings differ:"; sed 's/^/        /' /tmp/diff; fi
left=$(find "$HOME/.local" "$C" -iname '*bezel*' | grep -v autostart-scripts); [ -z "$left" ] && ok "no files left" || bad "left behind: $left"
[ "$KIND" = custom ] && check "edited colour back" 1,2,3 "$(k kdeglobals Colors:View BackgroundNormal)"
echo "$KIND: $fails failure(s)"; exit $fails
