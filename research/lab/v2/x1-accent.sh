#!/bin/bash
# Run 1 (offscreen part): an existing accent colour versus a Global Theme that carries its own scheme.
#   rig.sh dbus-run-session -- /repo/v2/x1-accent.sh
. /repo/v2/lib.sh
ID=org.example.bezelv2.dark
kw() { kwriteconfig6 --file kdeglobals --group General --key "$@"; }

echo "===== 1a. what does plasma-apply-colorscheme --accent-color persist? (fresh profile)"
fresh x1a; install_fix
q plasma-apply-colorscheme --accent-color '#926ee4'; echo "[exit $?]"
show "after --accent-color #926ee4 on a fresh profile (scheme still BreezeLight)"
grep -rn -i 'accent' "$XDG_CONFIG_HOME" | sed "s#$XDG_CONFIG_HOME/##"
q plasma-apply-colorscheme BreezeDark; echo "[exit $?]"
show "then plasma-apply-colorscheme BreezeDark (accent keys still set?)"

echo; echo "===== 1b. profile with a custom accent (as the Colours page stores it), then the theme is applied"
fresh x1b; install_fix
kw AccentColor 146,110,228; kw LastUsedCustomAccentColor 146,110,228
q plasma-apply-lookandfeel -a $ID; echo "[exit $?]"
show "custom accent 146,110,228 present, after plasma-apply-lookandfeel -a $ID"
echo "  -- attempt: delete the accent key, then plasma-apply-colorscheme BezelV2Dark"
kw AccentColor --delete ''
q plasma-apply-colorscheme BezelV2Dark; echo "[exit $?]"
show "after deleting AccentColor + plasma-apply-colorscheme BezelV2Dark"
echo "  -- attempt: re-apply the Global Theme"
q plasma-apply-lookandfeel -a $ID; echo "[exit $?]"
show "after deleting AccentColor + plasma-apply-lookandfeel -a $ID again"

echo; echo "===== 1c. same profile, but the installer clears the accent BEFORE applying"
fresh x1c; install_fix
kw AccentColor 146,110,228; kw LastUsedCustomAccentColor 146,110,228
kw AccentColor --delete ''
q plasma-apply-lookandfeel -a $ID; echo "[exit $?]"
show "accent deleted first, then theme applied (LastUsedCustomAccentColor left alone)"

echo; echo "===== 1d. AccentColor present but transparent / empty"
fresh x1d; install_fix
kw AccentColor 0,0,0,0
q plasma-apply-lookandfeel -a $ID >/dev/null; show "AccentColor=0,0,0,0 then theme"
fresh x1d2; install_fix
kw AccentColor ''
q plasma-apply-lookandfeel -a $ID >/dev/null; show "AccentColor= (empty) then theme"

echo; echo "===== 1e. accent-from-wallpaper profile (accentColorFromWallpaper=true, AccentColor = last wallpaper colour)"
fresh x1e; install_fix
kw accentColorFromWallpaper --type bool true; kw AccentColor 34,139,34
q plasma-apply-lookandfeel -a $ID; echo "[exit $?]"
show "wallpaper accent 34,139,34 present, after applying the theme"
echo "  -- fix: delete both keys, re-apply theme"
kw accentColorFromWallpaper --delete ''; kw AccentColor --delete ''
q plasma-apply-lookandfeel -a $ID >/dev/null
show "after deleting accentColorFromWallpaper + AccentColor and re-applying"

echo; echo "===== 1f. undo: put the recorded accent back and re-tint"
kw AccentColor 34,139,34; kw accentColorFromWallpaper --type bool true
q plasma-apply-colorscheme --accent-color 34,139,34; echo "[exit $?] (rgb triple as argument)"
q plasma-apply-colorscheme --accent-color '#228b22'; echo "[exit $?] (hex as argument)"
show "after restoring keys + plasma-apply-colorscheme --accent-color #228b22 (note accentColorFromWallpaper)"
