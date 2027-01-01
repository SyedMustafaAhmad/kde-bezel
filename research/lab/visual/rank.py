"""rank.py SHOTSDIR - share of pixels (percent) that one added file changes on each surface, against the four-background style"""
import glob, os, sys, numpy as np
from PIL import Image
d = sys.argv[1]; S = ["tasks", "launcher", "tray", "calendar", "notif", "krunner", "gallery"]; rows = []
L = lambda p: np.asarray(Image.open(p).convert("RGB")).astype(int)
base = {s: L(f"{d}/rk-stripes/{s}.png") for s in S if os.path.exists(f"{d}/rk-stripes/{s}.png")}
for o in sorted(glob.glob(f"{d}/one-*")) + [f"{d}/rk-full"]:
    r = []
    for s in S:
        try: a = L(f"{o}/{s}.png"); r.append(100 * (np.abs(a - base[s]).max(axis=2) > 12).mean())
        except Exception: r.append(float("nan"))
    rows.append((os.path.basename(o).replace("one-", ""), r))
print("| file | " + " | ".join(S) + " |\n|---|" + "---|" * len(S))
for n, r in sorted(rows, key=lambda t: -np.nansum(t[1])): print(f"| {n} | " + " | ".join(f"{v:.1f}" for v in r) + " |")
