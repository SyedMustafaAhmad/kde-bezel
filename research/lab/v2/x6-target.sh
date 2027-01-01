#!/bin/bash
# Run 6 (part 1): which target size does plasmashell hand to the wallpaper selector on a scaled / rotated output?
# A "ruler" package holds tiny PNGs whose NAMES are the plausible target sizes; the file plasmashell opens (strace) is the answer.
#   rig.sh env FRESH=1 STRACE=1 [ROTATE=right] /repo/rig/session.sh v2-x6-TAG WxH@SCALE /repo/v2/x6-target.sh
. /repo/v2/lib.sh
W=$RIG_W; H=$RIG_H; S=$RIG_SCALE
R=$XDG_DATA_HOME/wallpapers/Ruler; mkdir -p "$R/contents/images"
printf '{ "KPlugin": { "Id": "Ruler", "Name": "Ruler" } }\n' > "$R/metadata.json"
sizes=$(python3 - "$W" "$H" "$S" "${ROTATE:-none}" <<'P'
import sys, math
W, H, S, rot = int(sys.argv[1]), int(sys.argv[2]), float(sys.argv[3]), sys.argv[4]
if rot in ("right", "left"): W, H = H, W
lw, lh = round(W / S), round(H / S)          # logical size as KWin reports it
c = math.ceil(S)
out = set()
for (w, h) in [(W, H), (lw, lh), (lw * c, lh * c), (round(lw * S), round(lh * S)), (math.floor(lw * S), math.floor(lh * S)), (math.ceil(lw * S), math.ceil(lh * S)), (H, W)]:
    for dw in (-1, 0, 1):
        for dh in (-1, 0, 1):
            out.add("%dx%d" % (w + dw, h + dh))
print(" ".join(sorted(out)))
P
)
for s in $sizes; do magick -size 8x8 xc:gray "$R/contents/images/$s.png"; done
sleep 5
geo=$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'var g = screenGeometry(0); print(g.width + "x" + g.height)' 2>&1)
plasma-apply-wallpaperimage "$R" > /dev/null 2>&1; sleep 6
picked=$(grep -o 'wallpapers/Ruler/contents/images/[0-9x]*\.png' "$RIG_LOG/plasmashell.strace" | sort | uniq -c | sort -rn | awk '{print $2"("$1")"}' | sed 's#wallpapers/Ruler/contents/images/##' | tr '\n' ' ')
/usr/lib/qt6/bin/qml /repo/v2/dpr.qml > "$HOME/dpr.log" 2>&1
printf 'mode %sx%s scale %s rotate %-6s | logical (scripting API) %-10s | ruler file opened by plasmashell: %s| client probe: %s\n' "$RIG_W" "$RIG_H" "$S" "${ROTATE:-none}" "$geo" "$picked" "$(grep -o 'probe:.*' "$HOME/dpr.log" | head -1)"
