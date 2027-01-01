#!/bin/bash
# lockscreen.sh - which wallpaper does the lock screen load while the test theme is active, with the vendor's kscreenlockerrc in a system layer?
G="--file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image"
shot() { strace -f -qq -e trace=openat -o /tmp/l.strace timeout 7 $(ls /usr/lib/kscreenlocker_greet /usr/libexec/kscreenlocker_greet 2>/dev/null | head -1) --testing >/dev/null 2>&1; echo "$1: effective Image='$(kreadconfig6 $G)' user layer='$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 $G --default '<absent>')'"; echo "   opened: $(grep -vE 'ENOENT|O_DIRECTORY' /tmp/l.strace | grep -oE '"[^"]*/wallpapers/[^"]*\.(png|jpg|jxl)"' | sort -u | tr '\n' ' ')"; }
/repo/vendor/mkfix.sh ~/.local/share; plasma-apply-lookandfeel -a org.example.vendortest.dark --keep-auto >/dev/null 2>&1; sleep 2
shot "test theme active"
kwriteconfig6 $G ''; shot "user layer set to an empty string"
kwriteconfig6 $G "file://$HOME/.local/share/wallpapers/VendorTest"; shot "user layer set to the test wallpaper"
XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 $G --delete ''; echo "undo: user layer='$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 $G --default '<absent>')' effective='$(kreadconfig6 $G)'"
