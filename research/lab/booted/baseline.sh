#!/bin/sh
# baseline.sh record DIR | undo DIR - throwaway prototype of "record the user's own settings" and "complete undo".
# record: one line per key that exists in the USER's own files:  FILE <tab> GROUP[/SUBGROUP] <tab> KEY <tab> VALUE
# undo:   re-apply the previous Global Theme, then put back every recorded key and delete every listed key that was not there;
#         a key that the user set again AFTER choosing the test theme keeps the newer value.
DIR=$2; C=${XDG_CONFIG_HOME:-$HOME/.config}; T=$(printf '\t')
fixed() { cat <<'K'
kdeglobals|KDE|LookAndFeelPackage AutomaticLookAndFeel DefaultLightLookAndFeel DefaultDarkLookAndFeel widgetStyle contrast frameContrast
kdeglobals|General|ColorScheme ColorSchemeHash
kdeglobals|Icons|Theme
kdeglobals|WM|activeBackground activeForeground activeBlend inactiveBackground inactiveForeground inactiveBlend
plasmarc|Theme|name
kcminputrc|Mouse|cursorTheme
ksplashrc|KSplash|Theme Engine
kwinrc|org.kde.kdecoration2|library theme NoPlugin
K
}
# Not in the list because this theme's defaults do not name them, so Plasma leaves them alone: fonts, BorderSize, ButtonsOnLeft/Right,
# TabBox LayoutName, Windows Placement. A theme that names one of them must add it here. Accent keys: only if the tool changes them.
list() {   # every FILE<tab>GROUP<tab>KEY of interest: the fixed list plus whatever the colour groups of the user's kdeglobals hold now
    fixed | while IFS='|' read -r f g ks; do for k in $ks; do printf '%s\t%s\t%s\n' "$f" "$g" "$k"; done; done
    awk '/^\[/{ok=($0 ~ /^\[(Colors|ColorEffects):/); g=substr($0,2,length($0)-2); gsub(/\]\[/,"/",g); next} ok && /=/{sub(/=.*/,""); sub(/\[\$.*/,""); print "kdeglobals\t" g "\t" $0}' "$C/kdeglobals" 2>/dev/null
}
args() { case $1 in */*) printf -- '--group\n%s\n--group\n%s\n' "${1%%/*}" "${1#*/}";; *) printf -- '--group\n%s\n' "$1";; esac; }
run() { # TOOL FILE GROUP KEY rest...   with the lower configuration layers hidden
    t=$1 f=$2 g=$3 k=$4; shift 4; oifs=$IFS; IFS='
'; env XDG_CONFIG_DIRS=/nonexistent $t --file "$f" $(args "$g") --key "$k" "$@"; IFS=$oifs; }
record() { : > "$1"; list | sort -u | while IFS=$T read -r f g k; do v=$(run kreadconfig6 "$f" "$g" "$k" --default @@absent@@); [ "$v" = @@absent@@ ] || printf '%s\t%s\t%s\t%s\n' "$f" "$g" "$k" "$v" >> "$1"; done; }
nt() { case $1 in Colors*) ;; *) echo --notify;; esac; }
dump() { ( cd "$C/kdedefaults" 2>/dev/null && grep -n "" k* p*rc 2>/dev/null ); }
case $1 in
record)
    mkdir -p "$DIR"; record "$DIR/keys"; cat "$C/kdedefaults/package" > "$DIR/theme" 2>/dev/null
    [ -s "$DIR/theme" ] || kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop > "$DIR/theme"
    dump > "$DIR/kdedefaults"; echo "recorded $(wc -l < "$DIR/keys") keys, theme $(cat "$DIR/theme")" ;;
undo)
    prev=$(cat "$DIR/theme"); record "$DIR/now"; src=$DIR/keys
    # Applying a theme deletes these from the user's file, so whatever is there now was chosen later: keep it.
    grep -E "^(kdeglobals${T}(KDE${T}widgetStyle|Icons${T}Theme)|plasmarc|kcminputrc|ksplashrc|kwinrc)" "$DIR/now" > "$DIR/later"
    colours='^kdeglobals	(Colors:|ColorEffects:|WM	|General	ColorScheme|KDE	(frameC|c)ontrast)'
    if grep -q "^kdeglobals${T}General${T}ColorScheme${T}" "$DIR/now"; then   # a colour scheme chosen later: keep it with all its colours
        grep -E "$colours" "$DIR/now" >> "$DIR/later"; grep -v -E "$colours" "$DIR/keys" > "$DIR/src"; src=$DIR/src; fi
    # 1. rebuild the defaults layer. Without a display the tool aborts, so fall back to Qt's offscreen platform; verify the result
    [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ] || export QT_QPA_PLATFORM=offscreen
    plasma-apply-lookandfeel -a "$prev" --keep-auto >/dev/null 2>&1
    [ "$(cat "$C/kdedefaults/package")" = "$prev" ] || { echo "could not apply $prev, nothing else changed"; exit 1; }
    [ -n "${NOKEYS:-}" ] && exit 0
    { cut -f1-3 "$DIR/keys" "$DIR/later"; list; } | sort -u | while IFS=$T read -r f g k; do   # 2. the user's own layer
        line=$(grep -F "$f$T$g$T$k$T" "$DIR/later" || grep -F "$f$T$g$T$k$T" "$src")
        if [ -n "$line" ]; then run kwriteconfig6 "$f" "$g" "$k" $(nt "$g") -- "$(printf %s "$line" | cut -f4-)"; else run kwriteconfig6 "$f" "$g" "$k" $(nt "$g") --delete ''; fi
    done
    dump | diff "$DIR/kdedefaults" - && echo "kdedefaults identical"                       # 3. what a dropped key would leave behind
    for t in 0 2 3 5; do busctl --user emit /KGlobalSettings org.kde.KGlobalSettings notifyChange ii $t 0; done   # 4. palette, style, settings, cursor
    busctl --user emit /KIconLoader org.kde.KIconLoader iconChanged i 0
    busctl --user emit /KWin org.kde.KWin reloadConfig
    # 5. the GTK settings module of kded regenerates its files only when it hears that the Global Theme key changed: say so
    busctl --user emit /kdeglobals org.kde.kconfig.notify ConfigChanged 'a{saay}' 1 KDE 1 18 $(printf LookAndFeelPackage | od -An -tu1)
    echo "undone to $prev; kept $(wc -l < "$DIR/later") later choices" ;;
esac
