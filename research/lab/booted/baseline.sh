#!/bin/sh
# baseline.sh record DIR | undo DIR [PREVIOUS_THEME] - throwaway prototype of "record the user's own settings" and "complete undo".
# record: one line per key that exists in the USER's own files:  FILE <tab> GROUP[/SUBGROUP] <tab> KEY <tab> VALUE
# undo:   re-apply the previous Global Theme, then put every recorded key back and delete every listed key that was not there.
DIR=$2; C=${XDG_CONFIG_HOME:-$HOME/.config}; T=$(printf '\t'); H='env XDG_CONFIG_DIRS=/nonexistent'
fixed() { cat <<'K'
kdeglobals|KDE|widgetStyle LookAndFeelPackage AutomaticLookAndFeel DefaultLightLookAndFeel DefaultDarkLookAndFeel contrast frameContrast
kdeglobals|General|ColorScheme ColorSchemeHash AccentColor LastUsedCustomAccentColor accentColorFromWallpaper font fixed smallestReadableFont toolBarFont menuFont
kdeglobals|Icons|Theme
kdeglobals|WM|activeFont activeBackground activeForeground activeBlend inactiveBackground inactiveForeground inactiveBlend
plasmarc|Theme|name
kcminputrc|Mouse|cursorTheme
ksplashrc|KSplash|Theme Engine
kwinrc|TabBox|LayoutName DesktopLayout
kwinrc|org.kde.kdecoration2|library theme NoPlugin BorderSize ButtonsOnLeft ButtonsOnRight
kwinrc|Windows|Placement BorderlessMaximizedWindows
K
}
list() {   # every FILE<tab>GROUP<tab>KEY of interest: the fixed list plus whatever the colour groups of the user's kdeglobals hold now
    fixed | while IFS='|' read -r f g ks; do for k in $ks; do printf '%s\t%s\t%s\n' "$f" "$g" "$k"; done; done
    awk '/^\[/{ok=($0 ~ /^\[(Colors|ColorEffects):/); g=substr($0,2,length($0)-2); gsub(/\]\[/,"/",g); next} ok && /=/{sub(/=.*/,""); sub(/\[\$.*/,""); print "kdeglobals\t" g "\t" $0}' "$C/kdeglobals" 2>/dev/null
}
args() { case $1 in */*) printf -- '--group\n%s\n--group\n%s\n' "${1%%/*}" "${1#*/}";; *) printf -- '--group\n%s\n' "$1";; esac; }
run() { # TOOL FILE GROUP KEY rest...
    t=$1 f=$2 g=$3 k=$4; shift 4; oifs=$IFS; IFS='
'; $H $t --file "$f" $(args "$g") --key "$k" "$@"; IFS=$oifs; }
case $1 in
record)
    mkdir -p "$DIR"; : > "$DIR/keys"
    list | sort -u | while IFS=$T read -r f g k; do v=$(run kreadconfig6 "$f" "$g" "$k" --default @@absent@@); [ "$v" = @@absent@@ ] || printf '%s\t%s\t%s\t%s\n' "$f" "$g" "$k" "$v" >> "$DIR/keys"; done
    cat "$C/kdedefaults/package" > "$DIR/theme" 2>/dev/null
    [ -s "$DIR/theme" ] || kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop > "$DIR/theme"
    ( cd "$C/kdedefaults" 2>/dev/null && grep -n "" k* p*rc 2>/dev/null ) > "$DIR/kdedefaults"
    echo "recorded $(wc -l < "$DIR/keys") keys, theme $(cat "$DIR/theme")" ;;
undo)
    prev=$(cat "$DIR/theme")
    plasma-apply-lookandfeel -a "$prev" --keep-auto >/dev/null 2>&1                       # 1. rebuild the defaults layer
    [ -n "${NOKEYS:-}" ] && exit 0
    nt() { case $1 in Colors*) ;; *) echo --notify;; esac; }
    cut -f1-3 "$DIR/keys" | { cat; list; } | sort -u | while IFS=$T read -r f g k; do        # 2. the user's own layer
        if line=$(grep -F "$f$T$g$T$k$T" "$DIR/keys"); then run kwriteconfig6 "$f" "$g" "$k" $(nt "$g") -- "$(printf %s "$line" | cut -f4-)"; else run kwriteconfig6 "$f" "$g" "$k" $(nt "$g") --delete ''; fi
    done
    # 3. keys the test theme left in ~/.config/kdedefaults and the previous theme does not set
    ( cd "$C/kdedefaults" && grep -n "" k* p*rc 2>/dev/null ) > "$DIR/kdedefaults.now"; diff "$DIR/kdedefaults" "$DIR/kdedefaults.now" && echo "kdedefaults identical"
    # 4. tell running programs: palette, style, icons, cursor, window manager
    for t in 0 2 3 5; do busctl --user emit /KGlobalSettings org.kde.KGlobalSettings notifyChange ii $t 0; done
    busctl --user emit /KIconLoader org.kde.KIconLoader iconChanged i 0
    busctl --user emit /KWin org.kde.KWin reloadConfig
    echo "undone to $prev" ;;
esac
