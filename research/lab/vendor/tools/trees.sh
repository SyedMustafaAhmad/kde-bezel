#!/bin/bash
# trees.sh - assemble per-vendor overlay trees (data files only) from the extracted packages/images
set -eu
D=${DL:?directory with f45 f44 cachy tw deb img-bazzite img-aurora} T=${VR_TREES:?output directory}; mkdir -p $T
fed() { for p in kde-settings kde-settings-plasma plasma-lookandfeel-fedora desktop-backgrounds-kde "$2"; do cp -a $D/$1/$p/x/. $T/$3/; done; }
for v in fedora45 fedora44 bazzite aurora cachyos opensuse debian arch; do rm -rf $T/$v; mkdir -p $T/$v; done
fed f45 f45-backgrounds-kde fedora45; fed f44 f44-backgrounds-kde fedora44
img() { # data files of an image that differ from stock Plasma
  for p in etc/xdg/kdeglobals etc/xdg/kscreenlockerrc etc/xdg/konsolerc etc/xdg/gtk-3.0 etc/xdg/gtk-2.0 etc/xdg/ktrashrc etc/xdg/plasma-workspace etc/xdg/kcminputrc etc/xdg/kwinrc etc/xdg/plasmarc etc/skel usr/share/kde-settings usr/share/plasma/look-and-feel usr/share/plasma/desktoptheme usr/share/plasma/shells usr/share/color-schemes usr/share/wallpapers usr/share/backgrounds; do
    [ -e $D/img-$1/x/$p ] || continue; mkdir -p $T/$1/$(dirname $p); cp -a $D/img-$1/x/$p $T/$1/$(dirname $p)/; done; }
img bazzite; [ -s $D/img-aurora/done.txt ] && img aurora
cp -a $D/cachy/x/. $T/cachyos/; rm -f $T/cachyos/.[A-Z]*
for p in plasma6-branding-openSUSE plasma6-theme-openSUSE wallpaper-branding-openSUSE; do cp -a $D/tw/$p/x/. $T/opensuse/; done
cp -a $D/deb/desktop-base/x/. $T/debian/; ln -sfn /usr/share/desktop-base/active-theme/wallpaper $T/debian/usr/share/wallpapers/DebianTheme
for v in $T/*; do rm -rf $v/etc/pam.d $v/etc/profile.d $v/etc/xdg/autostart $v/usr/lib/rpm $v/usr/share/polkit-1; echo "$v $(find $v -type f | wc -l)"; done
# make sure nothing executable/binary got in
find $T -name '*.so*' | head
# login screen cases (gr-*): the greeter also reads /usr/lib/plasmalogin and /etc/plasmalogin.conf; Fedora's JPEG XL wallpaper is replaced
# by two flat PNG files (green, dark green) because a single pixel then tells which picture is on screen
W='[Greeter][Wallpaper][org.kde.image][General]\nImage=file:///lab/homes/greeter-%s/wallpapers/VendorTest\n'
for c in vendor kcmsync admin dropin; do rm -rf $T/gr-$c; cp -a $T/fedora45 $T/gr-$c; cp -a $D/f45/kde-settings-plasmalogin/x/. $T/gr-$c/; cp $D/f45/plasma-login-manager/x/etc/plasmalogin.conf $T/gr-$c/etc/
  P=$T/gr-$c/usr/share/wallpapers/F45/contents; rm -f $P/images/*.jxl $P/images_dark/*.jxl; convert -size 1920x1200 'xc:rgb(0,120,60)' $P/images/1920x1200.png; convert -size 1920x1200 'xc:rgb(0,40,20)' $P/images_dark/1920x1200.png; done
mkdir -p $T/gr-noimage $T/gr-dropin/etc/plasmalogin.conf.d; printf "$W" admin >> $T/gr-admin/etc/plasmalogin.conf; printf "$W" dropin > $T/gr-dropin/etc/plasmalogin.conf.d/50-test.conf
for v in bazzite aurora; do rm -rf $T/gr-$v; cp -a $T/$v $T/gr-$v; mkdir -p $T/gr-$v/usr/lib/plasmalogin; cp -a $D/img-$v/x/usr/lib/plasmalogin/. $T/gr-$v/usr/lib/plasmalogin/; done; rm -rf $T/gr-cachyos; cp -a $T/cachyos $T/gr-cachyos
