"""mkwall.py OUTDIR - wallpaper sharpness material: VisChk (1 px checkerboards at native panel sizes) and VisSvg (one 3000x2000.svg, one 5120x2880.svg)."""
import json, os, sys, numpy as np
from PIL import Image
o = sys.argv[1]
def meta(n): os.makedirs(f"{o}/{n}/contents/images", exist_ok=True); json.dump({"KPackageStructure": "Wallpaper/Images", "KPlugin": {"Id": n, "Name": n, "License": "CC0-1.0"}}, open(f"{o}/{n}/metadata.json", "w"))
meta("VisChk")
for w, h in ((1920, 1200), (2256, 1504), (2560, 1600), (2880, 1920), (3440, 1440)):
    y, x = np.mgrid[0:h, 0:w]; Image.fromarray((((x+y) % 2)*255).astype(np.uint8)).save(f"{o}/VisChk/contents/images/{w}x{h}.png")
def art(W, H):
    b = f'<rect width="{W}" height="{H}" fill="#123"/>'
    for i in range(12): b += f'<line x1="{W*.1+i*40}" y1="{H*.2}" x2="{W*.1+i*40+300}" y2="{H*.7}" stroke="#fff" stroke-width="{1+i/2}"/><circle cx="{W*.6}" cy="{H*.45}" r="{60+i*30}" fill="none" stroke="#f80" stroke-width="{1+i/3}"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{b}</svg>'
meta("VisSvg")
for w, h in ((3000, 2000), (5120, 2880)): open(f"{o}/VisSvg/contents/images/{w}x{h}.svg", "w").write(art(w, h))
