# lib.sh - helpers shared by the v2 verification scripts (source it inside the rig).
# fresh NAME: new throwaway HOME with the environment startplasma would set; installs nothing.
fresh() {
  export HOME=/lab/homes/v2-$1
  rm -rf "$HOME"; mkdir -p "$HOME"
  export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share XDG_CACHE_HOME=$HOME/.cache XDG_STATE_HOME=$HOME/.local/state
  mkdir -p "$XDG_CONFIG_HOME/kdedefaults" "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME"
  export XDG_CONFIG_DIRS=$XDG_CONFIG_HOME/kdedefaults:/etc/xdg
  export QT_QPA_PLATFORM=${QT_QPA_PLATFORM:-offscreen} QT_FORCE_STDERR_LOGGING=1
  cd "$HOME"
}
# install_fix [cp|ln]: put the fixtures of /lab/v2/fix into the user data directory (copy, or symlink for run 7).
install_fix() {
  local how=${1:-cp} F=/lab/v2/fix
  mkdir -p "$XDG_DATA_HOME/color-schemes" "$XDG_DATA_HOME/plasma/look-and-feel" "$XDG_DATA_HOME/plasma/desktoptheme" "$XDG_DATA_HOME/wallpapers"
  if [ "$how" = ln ]; then
    ln -s "$F"/color-schemes/*.colors "$XDG_DATA_HOME/color-schemes/"
    ln -s "$F"/look-and-feel/* "$XDG_DATA_HOME/plasma/look-and-feel/"
    ln -s "$F/desktoptheme/bezelv2" "$XDG_DATA_HOME/plasma/desktoptheme/"
    ln -s "$F/wallpapers/BezelV2" "$XDG_DATA_HOME/wallpapers/"
  else
    cp "$F"/color-schemes/*.colors "$XDG_DATA_HOME/color-schemes/"
    cp -r "$F"/look-and-feel/* "$XDG_DATA_HOME/plasma/look-and-feel/"
    cp -r "$F/desktoptheme/bezelv2" "$XDG_DATA_HOME/plasma/desktoptheme/"
    cp -r "$F/wallpapers/BezelV2" "$XDG_DATA_HOME/wallpapers/"
  fi
}
# ini FILE GROUP KEY: raw value from ONE file (no cascading). GROUP is written as in the file, e.g. 'Colors:Header][Inactive'.
# prints the value and returns 0 if the key line exists (even when empty), returns 1 if it does not.
ini() {
  awk -v g="[$2]" -v k="$3" '
    /^\[/ { cur = $0; next }
    cur == g { i = index($0, "="); if (i && substr($0, 1, i - 1) == k) { print substr($0, i + 1); found = 1; exit } }
    END { exit found ? 0 : 1 }' "$1" 2>/dev/null
}
show() { # label: print the keys that matter for the accent question, user file then kdedefaults
  local u=$XDG_CONFIG_HOME/kdeglobals d=$XDG_CONFIG_HOME/kdedefaults/kdeglobals k v
  echo "--- $1"
  for k in 'General|ColorScheme' 'General|AccentColor' 'General|LastUsedCustomAccentColor' 'General|accentColorFromWallpaper' \
           'Colors:Selection|BackgroundNormal' 'Colors:Selection|ForegroundNormal' 'Colors:View|DecorationFocus' 'Colors:View|DecorationHover' \
           'Colors:View|ForegroundActive' 'Colors:View|ForegroundLink' 'Colors:Window|DecorationFocus' 'Colors:Button|BackgroundAlternate' \
           'Colors:View|BackgroundNormal' 'WM|activeBackground' 'KDE|LookAndFeelPackage'; do
    if v=$(ini "$u" "${k%|*}" "${k#*|}"); then printf '  user  [%s] %s=%s\n' "${k%|*}" "${k#*|}" "$v"; else printf '  user  [%s] %s  (absent)\n' "${k%|*}" "${k#*|}"; fi
  done
  v=$(ini "$d" General ColorScheme) && echo "  kdedefaults [General] ColorScheme=$v"
  [ -f "$XDG_CONFIG_HOME/kdedefaults/package" ] && echo "  kdedefaults/package=$(cat "$XDG_CONFIG_HOME/kdedefaults/package")"
  return 0
}
q() { "$@" 2>&1 | grep -v -E 'xrdb|xcb_connect|kf.dbusaddons|QDBusConnection|could not send|Failed to connect' ; return ${PIPESTATUS[0]}; }
# lk LABEL: the Global Theme bookkeeping keys, USER file only (raw), plus what cascades through kreadconfig6, plus kdedefaults/package
lk() {
  local u=$XDG_CONFIG_HOME/kdeglobals k v out=""
  for k in LookAndFeelPackage DefaultLightLookAndFeel DefaultDarkLookAndFeel AutomaticLookAndFeel; do
    if v=$(ini "$u" KDE "$k"); then out="$out $k=$v"; else out="$out $k=(absent)"; fi
  done
  printf '%-58s|%s | package=%s | kdedefaults ColorScheme=%s\n' "$1" "$out" "$(cat "$XDG_CONFIG_HOME/kdedefaults/package" 2>/dev/null)" "$(ini "$XDG_CONFIG_HOME/kdedefaults/kdeglobals" General ColorScheme)"
}
