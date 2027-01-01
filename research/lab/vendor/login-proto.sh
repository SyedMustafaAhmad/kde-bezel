#!/bin/bash
# login-proto.sh apply THEME_ID WALLPAPER DATADIR | undo     TEST PROTOTYPE, runs as root in the rig only.
# Shows the smallest set of writes that gives Plasma Login Manager the look of a theme that lives in a user's home.
# Nothing under /usr is touched. Files below the greeter's home are written as the greeter's own user (that directory belongs
# to an unprivileged account, so root must not follow links in it); the source is passed through a pipe because that account cannot
# read the user's home.
set -eu
H=$(getent passwd plasmalogin | cut -d: -f6); C=/etc/plasmalogin.conf; B=/var/lib/vendortest-login; G="--group Greeter --group Wallpaper --group org.kde.image --group General"
as() { setpriv --reuid plasmalogin --regid plasmalogin --clear-groups env HOME="$H" XDG_CONFIG_DIRS=/nonexistent "$@"; }
case $1 in
apply) id=$2 wp=$3 src=$4; [ -e $B ] && { echo "already applied"; exit 1; }; mkdir -m 700 $B
  tar -C "$H" -cf $B/config.tar $([ -e "$H/.config" ] && echo .config) --files-from /dev/null; [ -e $C ] && cp -a $C $B/plasmalogin.conf
  scheme=$(sed -n 's/^ColorScheme=//p' "$src/plasma/look-and-feel/$id/contents/defaults") style=$(sed -n '/plasmarc/,/name=/s/^name=//p' "$src/plasma/look-and-feel/$id/contents/defaults")
  L="plasma/look-and-feel/$id plasma/desktoptheme/$style color-schemes/$scheme.colors wallpapers/$wp"; echo "$L" > $B/files
  as mkdir -p "$H/.local/share" "$H/.config"; tar -C "$src" -cf - $L | as tar -C "$H/.local/share" -xf -
  as kwriteconfig6 --file "$H/.config/kdeglobals" --group KDE --key LookAndFeelPackage "$id"; as rm -rf "$H/.cache" "$H/.config/kdedefaults"
  kwriteconfig6 --file $C $G --key Image "file://$H/.local/share/wallpapers/$wp"; chmod 644 $C
  command -v restorecon >/dev/null && restorecon -RF "$H" $C || true;;
undo) as rm -rf "$H/.config" "$H/.cache"; as tar -C "$H" -xf - < $B/config.tar
  for f in $(cat $B/files); do as rm -rf "$H/.local/share/$f"; done
  as find "$H/.local" -type d -empty -delete
  if [ -e $B/plasmalogin.conf ]; then cp -a $B/plasmalogin.conf $C; else rm -f $C; fi; rm -rf $B
  command -v restorecon >/dev/null && restorecon -RF "$H" $C || true;;
esac
