#!/bin/bash
# switch.sh VENDOR_ID OUTDIR - inside a session: vendor theme -> test theme -> vendor theme (appearance only), then the vendor
# theme again with its layout; the configuration is snapshotted after every step so that the steps can be compared.
O=/lab/switch/$NAME_V; rm -rf "$O"; mkdir -p "$O"
ID=$(cat ~/.config/kdedefaults/package)
eff() { for k in "kdeglobals KDE LookAndFeelPackage" "kdeglobals General ColorScheme" "kdeglobals Icons Theme" "kdeglobals KDE widgetStyle" "kdeglobals General font" "kdeglobals General fixed" "kdeglobals KDE AnimationDurationFactor" "kdeglobals General AccentColor" "kdeglobals KDE DefaultLightLookAndFeel" "kdeglobals KDE DefaultDarkLookAndFeel" "plasmarc Theme name" "kcminputrc Mouse cursorTheme" "ksplashrc KSplash Theme" "ksplashrc KSplash Engine" "kwinrc org.kde.kdecoration2 library" "kwinrc org.kde.kdecoration2 theme" "kwinrc TabBox LayoutName" "kwinrc Windows Placement"; do
    set -- $k; printf '%s [%s] %s = %s (user layer: %s)\n' $1 $2 $3 "$(kreadconfig6 --file $1 --group $2 --key $3 --default '<unset>')" "$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file $1 --group $2 --key $3 --default '<absent>')"; done; }
step() { sleep 4; mkdir -p "$O/$1"; cp -r ~/.config/{kdeglobals,kwinrc,kdedefaults,plasmashellrc,plasma-org.kde.plasma.desktop-appletsrc,gtk-3.0} ~/.config/ksplashrc "$O/$1/" 2>/dev/null; { eff; /repo/vendor/panels.sh; } | grep . > "$O/$1/effective.txt"; }
step 0-vendor
/repo/vendor/mkfix.sh ~/.local/share
plasma-apply-lookandfeel -a org.example.vendortest.dark --keep-auto >/dev/null 2>&1; step 1-test
plasma-apply-lookandfeel -a "$ID" --keep-auto >/dev/null 2>&1; step 2-back
plasma-apply-lookandfeel -a "$ID" --keep-auto --resetLayout >/dev/null 2>&1; step 3-back-layout
echo "vendor id: $ID"; cd "$O"
echo "### effective: vendor -> test"; diff 0-vendor/effective.txt 1-test/effective.txt | grep '^[<>]'
echo "### effective: vendor -> after returning"; diff 0-vendor/effective.txt 2-back/effective.txt | grep '^[<>]'
echo "### files: vendor -> after returning"; diff -r 0-vendor 2-back -x effective.txt | grep -vE '^[0-9,]+[acd][0-9,]+$' | head -60
echo "### effective: after returning -> with --resetLayout"; diff 2-back/effective.txt 3-back-layout/effective.txt | grep '^[<>]'
echo "### files: first login -> reset by --resetLayout (kwinrc, kdedefaults, kdeglobals)"; for f in kwinrc kdedefaults kdeglobals; do diff -r 0-vendor/$f 3-back-layout/$f; done | grep '^[<>]'
true
