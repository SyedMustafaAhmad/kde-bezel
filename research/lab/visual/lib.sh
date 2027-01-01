# lib.sh - helpers for scene scripts (source it). Output goes to $OUT (default /lab/shots).
OUT=${OUT:-/lab/shots}; mkdir -p "$OUT"
FI=/lab/bin/fakeinput
ps_eval() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
# shot NAME [GEOM]   whole desktop, or an ImageMagick crop such as 800x300+0+1200
shot() { rm -f "$OUT/$1.png"; spectacle -b -n -f -o "$OUT/$1.png" >/dev/null 2>&1; for _ in $(seq 50); do [ -s "$OUT/$1.png" ] && break; sleep 0.1; done; sleep 0.3
         [ -n "${2:-}" ] && magick "$OUT/$1.png" -crop "$2" +repage "$OUT/$1.png"; [ -s "$OUT/$1.png" ] || echo "shot $1 FAILED"; }
fi_() { "$FI" "$@"; }
settle() { sleep "${1:-10}"; }                       # the shell needs ~8 s on llvmpipe to draw everything
app() { local n=$1; shift; setsid "$@" > "$RIG_LOG/app-$n.log" 2>&1 & }
# win_place CLASS X Y W H    move/resize a window (logical px) through a KWin script
kwin_js() { local f; f=$(mktemp /tmp/kwXXXX.js); printf '%s\n' "$1" > "$f"; local id; id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$f" "s$RANDOM"); qdbus6 org.kde.KWin /Scripting/Script$id org.kde.kwin.Script.run >/dev/null; sleep 0.5; }
win_place() { kwin_js "for (const w of workspace.windowList()) if (String(w.resourceClass).includes('$1')) { w.frameGeometry = {x:$2,y:$3,width:$4,height:$5}; }"; }
win_list() { kwin_js "for (const w of workspace.windowList()) print('WIN', w.resourceClass, w.caption, JSON.stringify(w.frameGeometry), w.layer);"; grep -a 'WIN ' "$RIG_LOG/kwin.log" | tail -20; }
win_activate() { kwin_js "for (const w of workspace.windowList()) if (String(w.resourceClass).includes('$1')) workspace.activeWindow = w;"; }
win_close() { kwin_js "for (const w of workspace.windowList()) if (String(w.resourceClass).includes('$1')) w.closeWindow();"; }
