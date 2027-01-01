#!/bin/bash
# greeter-prep.sh - homes for greeter.sh: what System Settings copies, and what an administrator command could install
for c in admin dropin noimage; do H=/lab/homes/greeter-$c; rm -rf $H; mkdir -p $H/.config $H/.local/share $H/wallpapers
  /repo/vendor/mkfix.sh $H/.local/share; cp -r $H/.local/share/wallpapers/VendorTest $H/wallpapers/
  printf '[KDE]\nLookAndFeelPackage=org.example.vendortest.dark\n' > $H/.config/kdeglobals; done
rm -rf /lab/homes/greeter-vendor /lab/homes/greeter-kcmsync; H=/lab/homes/greeter-kcmsync; mkdir -p $H/.config
# exactly the files of PlasmaLoginKcm::synchronizeSettings(), taken from a user who had picked the test theme from ~/.local/share
for f in kdeglobals plasmarc plasma-localerc kcminputrc kwinoutputconfig.json kxkbrc; do cp /lab/switch/fedora45/1-test/$f $H/.config/ 2>/dev/null; done; ls -A $H/.config; grep -A1 'KDE\]' $H/.config/kdeglobals
