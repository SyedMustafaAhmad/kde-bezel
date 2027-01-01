#!/bin/sh
# follow-sync.sh - throwaway prototype of the "sync" step: make the extras match the active Global Theme. Idempotent.
# State: one file per extra in $ST/extras/NAME. Line 1: written | user. Line 2: the value we wrote (or the panel's old value).
. "${LEDGER:-$HOME/.local/share/bootedtest/ledger.sh}"
ST=${XDG_STATE_HOME:-$HOME/.local/state}/bootedtest; mkdir -p "$ST/extras"
PKG=${XDG_CONFIG_HOME:-$HOME/.config}/kdedefaults/package
log() { echo "$(date +%s.%N | cut -c1-14) [$$ ${TAG:-svc}] $*" >> "$ST/sync.log"; }
log "start id=$(cat "$PKG" 2>/dev/null) XDG_CONFIG_DIRS=${XDG_CONFIG_DIRS:-unset} WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-unset}"
[ -n "${NOLOCK:-}" ] || { exec 9> "$ST/lock"; flock 9; }

extra_on() { # NAME FILE KEY VALUE GROUP...
    n=$1 f=$2 k=$3 val=$4; shift 4
    s=$(sed -n 1p "$ST/extras/$n" 2>/dev/null)
    if cur=$(bz_read "$f" "$k" "$@"); then
        [ "$s" = written ] && [ "$cur" = "$(sed -n 2p "$ST/extras/$n")" ] && return 0      # ours, in place
        [ "$s" = user ] || { printf 'user\n' > "$ST/extras/$n"; log "$n: user value '$cur' kept"; }
        return 0
    fi
    [ "$s" = user ] && return 0
    [ "$s" = written ] && { printf 'user\n' > "$ST/extras/$n"; log "$n: user reset it to the default, kept"; return 0; }
    printf 'written\n%s\n' "$val" > "$ST/extras/$n"                                          # journal first, then write
    bz_write "$f" "$k" "$val" "$@" || { : > "$ST/extras/$n"; log "$n: locked"; return 0; }
    log "$n: wrote $val"; dirty=1
}
extra_off() { # NAME FILE KEY GROUP...
    n=$1 f=$2 k=$3; shift 3
    [ "$(sed -n 1p "$ST/extras/$n" 2>/dev/null)" = written ] || return 0
    w=$(sed -n 2p "$ST/extras/$n")
    if cur=$(bz_read "$f" "$k" "$@") && [ "$cur" = "$w" ]; then
        bz_restore "$f" "$k" absent '' "$@"; log "$n: removed"; dirty=1; : > "$ST/extras/$n"
    else
        printf 'user\n' > "$ST/extras/$n"; log "$n: changed by the user since, left alone"
    fi
}
js() { busctl --user --timeout=10 call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1" | sed 's/^s "//; s/"$//; s/\\n/\n/g'; }
panels_on() {  # records "id old-height", sets 60; a panel already recorded is never touched again
    # Right after a login the panels have no window yet and report fallback values (height 0 if none is stored): wait for real ones.
    for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
        ps=$(js "panels().forEach(p => print(p.id + ' ' + p.height + '\n'))"); [ -n "$ps" ] && ! echo "$ps" | grep -q ' 0$' && break; sleep 0.5; done
    echo "$ps" | while read -r id h; do [ "$h" = 0 ] && continue
        [ -n "$id" ] && [ ! -s "$ST/extras/panel-$id" ] || continue
        printf 'written\n%s\n' "$h" > "$ST/extras/panel-$id"
        js "panelById($id).height = 60" > /dev/null; log "panel $id: height $h -> 60"
    done
}
panels_off() {
    for p in "$ST"/extras/panel-*; do
        [ -s "$p" ] || continue
        pi=${p##*-} h=$(sed -n 2p "$p")
        if ! busctl --user status org.kde.plasmashell >/dev/null 2>&1; then           # no shell running: edit its file instead
            [ "$(bz_read plasmashellrc thickness PlasmaViews "Panel $pi" Defaults)" = 60 ] && bz_write plasmashellrc thickness "$h" PlasmaViews "Panel $pi" Defaults && log "panel $pi: file set to $h"
            : > "$p"; continue
        fi
        r=$(js "var p = panelById($pi); if (!p) print('gone'); else if (p.height != 60) print('kept ' + p.height); else { p.height = $h; print('restored ' + p.height) }")
        log "panel $pi: $r"; : > "$p"
    done
}
while :; do
    id=$(cat "$PKG" 2>/dev/null); dirty=; [ "${1:-}" = off ] && id=off-requested      # "sync off": revert the extras whatever the theme is
    case $id in
    org.example.booted.*)
        extra_on anim kdeglobals AnimationDurationFactor 0.5 KDE
        extra_on shadow breezerc ShadowStrength 128 Common
        extra_on align breezerc TitleAlignment AlignLeft Windeco
        panels_on ;;
    '') log "empty id, nothing to do" ;;
    *)
        extra_off anim kdeglobals AnimationDurationFactor KDE
        extra_off shadow breezerc ShadowStrength Common
        extra_off align breezerc TitleAlignment Windeco
        panels_off ;;
    esac
    if [ -n "$dirty" ]; then
        busctl --user emit /KGlobalSettings org.kde.KGlobalSettings notifyChange ii 3 0
        busctl --user emit /KWin org.kde.KWin reloadConfig
    fi
    [ "${1:-}" = off ] || [ "$(cat "$PKG" 2>/dev/null)" = "$id" ] && break      # the theme changed while we worked: go round again
    log "id changed while working"
done
log "done id=$id"
