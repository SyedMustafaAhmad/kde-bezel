#!/bin/bash
# explicit-wallpaper.sh - vendors that write an explicit Image: does the test theme's wallpaper appear, and how to clear the value
. /repo/vendor/vendor-tests.sh; A=~/.config/plasma-org.kde.plasma.desktop-appletsrc
px() { rm -f /tmp/s.png; spectacle -b -n -f -o /tmp/s.png >/dev/null 2>&1; sleep 1; echo "  centre pixel: $(magick /tmp/s.png -format '%[pixel:p{960,500}]' info:)"; }
img() { sleep 2; grep -n '^Image=' $A || echo "  no Image key in appletsrc"; }
/repo/vendor/mkfix.sh ~/.local/share
echo "1 vendor:"; img; px
plasma-apply-lookandfeel -a org.example.vendortest.dark --keep-auto >/dev/null 2>&1; sleep 3; echo "2 test theme applied:"; img; px
js 'createActivity("second")'; sleep 2; echo "3 new activity created while the test theme is active:"; img; js 'activities().forEach(a=>desktopsForActivity(a).forEach(d=>{d.currentConfigGroup=["Wallpaper","org.kde.image","General"]; print("  activity "+a.slice(0,4)+" Image="+d.readConfig("Image","<unset>")+"\n")}))'
js 'desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper","org.kde.image","General"]; d.writeConfig("Image",""); d.reloadConfig();})'; echo "4 Image set to an empty string through the shell:"; img; px
plasma-apply-lookandfeel -a org.example.vendortest.dark --keep-auto --resetLayout >/dev/null 2>&1; sleep 5; echo "5 layout of the test theme (it has none: Breeze's is used):"; img; grep -nE '^(icon|launchers)=' $A; px
echo "6 back to the vendor theme, appearance only:"; plasma-apply-lookandfeel -a "$(vendor_id)" --keep-auto >/dev/null 2>&1; img; px
echo "7 vendor theme with its layout:"; plasma-apply-lookandfeel -a "$(vendor_id)" --keep-auto --resetLayout >/dev/null 2>&1; sleep 4; img; grep -nE '^(icon|launchers)=' $A
