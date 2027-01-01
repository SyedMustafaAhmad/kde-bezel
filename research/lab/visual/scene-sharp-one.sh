#!/bin/bash
# scene-sharp-one.sh - as scene-sharp.sh, but the package contains ONLY the file of the native size, so no other size can be picked
. /repo/visual/lib.sh
settle 7; w=~/.local/share/wallpapers; mkdir -p $w/One/contents/images; sed 's/VisChk/One/g' $w/VisChk/metadata.json > $w/One/metadata.json; cp $w/VisChk/contents/images/${RIG_W}x$RIG_H.png $w/One/contents/images/
for s in 1.5 1.6 2 1.25 1.75; do kscreen-doctor output.Virtual-0.scale.$s >/dev/null 2>&1; sleep 2
  plasma-apply-wallpaperimage $w/One >/dev/null 2>&1; sleep 4; shot tmp
  echo -n "logical $(ps_eval 'var g=screenGeometry(0); print(g.width+"x"+g.height)') " >> "$OUT/sharp.txt"
  python - "$OUT/tmp.png" "$w/One/contents/images/${RIG_W}x$RIG_H.png" "$s" >> "$OUT/sharp.txt" <<'P'
import sys, numpy as np
from PIL import Image
a = np.asarray(Image.open(sys.argv[1]).convert("L")).astype(int); b = np.asarray(Image.open(sys.argv[2]).convert("L")).astype(int)
h = int(a.shape[0]*.9); d = np.abs(a[:h]-b[:h]) > 2; rows = d.mean(axis=1)
print(f"{a.shape[1]}x{a.shape[0]} scale {sys.argv[3]}: differing pixels {100*d.mean():.3f} %, rows touched {(rows>0).sum()} of {h}, mean abs error {np.abs(a[:h]-b[:h]).mean():.1f}")
P
done; rm -f "$OUT/tmp.png"; cat "$OUT/sharp.txt"
