#!/bin/bash
# greeter.sh CASE - emulate Plasma Login Manager's greeter session inside the rig, run as user "lab" but with the greeter's
# HOME layout (/lab/homes/greeter-CASE stands for /var/lib/plasmalogin): the real startplasma-login-wayland prepares the
# configuration, then KWin (virtual), plasma-login-wallpaper and plasma-login-greeter --test are started as its units do.
set -u
C=$1; export HOME=/lab/homes/greeter-$C; O=/lab/greeter; mkdir -p $O "$HOME"; cd "$HOME"
export LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe QT_FORCE_STDERR_LOGGING=1 XDG_SESSION_TYPE=wayland KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 KWIN_WAYLAND_NO_PERMISSION_CHECKS=1
export QT_LOGGING_RULES='*.debug=false;qt.qpa.wayland.warning=false'; unset XDG_CONFIG_DIRS
exec dbus-run-session -- /bin/bash -c ' exec 2>'$O/$C.log'
  timeout 4 startplasma-login-wayland >&2
  export XDG_CONFIG_DIRS=$HOME/.config/kdedefaults:/etc/xdg QT_QPA_PLATFORMTHEME=kde QT_AUTO_SCREEN_SCALE_FACTOR=0
  echo "package=$(cat .config/kdedefaults/package)"
  for k in "kdeglobals KDE LookAndFeelPackage" "kdeglobals General ColorScheme" "kdeglobals Colors:Window BackgroundNormal" "kdeglobals Colors:View DecorationFocus" "kdeglobals General font" "plasmarc Theme name" "kcminputrc Mouse cursorTheme"; do set -- $k; echo "  $1 [$2] $3 = $(kreadconfig6 --file $1 --group $2 --key $3 --default "<unset>")"; done
  LD_PRELOAD=/lab/bin/fake-udmabuf.so kwin_wayland --virtual --width 1504 --height 1003 --no-lockscreen --no-global-shortcuts --no-kactivities --socket greeter-rig >&2 &
  for i in $(seq 80); do [ -S $XDG_RUNTIME_DIR/greeter-rig ] && break; sleep 0.1; done
  export WAYLAND_DISPLAY=greeter-rig QT_QPA_PLATFORM=wayland; dbus-update-activation-environment --all
  strace -f -qq -e trace=openat -o /tmp/wp.strace plasma-login-wallpaper >&2 &
  sleep 5; spectacle -b -n -f -o '$O/$C-wallpaper.png' >&2; sleep 2
  echo "  centre pixel of the wallpaper on screen: $(magick '$O/$C-wallpaper.png' -format "%[pixel:p{752,500}]" info:)"
  /usr/lib/plasma-login-greeter ${GREETER_ARGS:-} >&2 &
  sleep 6; /lab/bin/fakeinput move 752 500 click >&2; sleep 3
  echo "  wallpaper file opened: $(grep -vE "ENOENT|O_DIRECTORY" /tmp/wp.strace | grep -oE "\"[^\"]*/(wallpapers|backgrounds)/[^\"]*\.(png|jpg|jxl)\"" | sort -u | tr "\n" " ")"
  spectacle -b -n -f -o '$O/$C.png' >&2; sleep 2; ls -la '$O/$C.png'
  true'
