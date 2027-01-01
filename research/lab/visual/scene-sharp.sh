#!/bin/bash
# scene-sharp.sh - is a native-size wallpaper pixel-exact? Writes sharp.txt
. /repo/visual/lib.sh
settle 7; w=~/.local/share/wallpapers
for s in 1 1.5 1.6 2; do kscreen-doctor output.Virtual-0.scale.$s >/dev/null 2>&1; sleep 2
  plasma-apply-wallpaperimage $w/VisChk >/dev/null 2>&1; sleep 5; shot tmp
  python - "$OUT/tmp.png" "$w/VisChk/contents/images/${RIG_W}x$RIG_H.png" "$s" >> "$OUT/sharp.txt" <<'P'
import sys, numpy as np
from PIL import Image
a = np.asarray(Image.open(sys.argv[1]).convert("L")).astype(int); b = np.asarray(Image.open(sys.argv[2]).convert("L")).astype(int)
h = int(a.shape[0]*.9); d = np.abs(a[:h]-b[:h]); print(f"{a.shape[1]}x{a.shape[0]} scale {sys.argv[3]}: differing pixels {100*(d>2).mean():.3f} %, screenshot values {np.unique(a[:h])[:5]}")
P
  plasma-apply-wallpaperimage $w/VisSvg >/dev/null 2>&1; sleep 6; shot svg-$s
done; rm -f "$OUT/tmp.png"; cat "$OUT/sharp.txt"
