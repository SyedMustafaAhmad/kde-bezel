"""stripes.py FIXTURE_HOME - replace the VisTestWall art by diagonal hard-edged stripes: blur and blur-mask errors become obvious."""
import glob, sys, numpy as np
from PIL import Image
for f in glob.glob(sys.argv[1] + "/.local/share/wallpapers/VisTestWall/contents/*/*.png"):
    w, h = map(int, f.split("/")[-1][:-4].split("x")); y, x = np.mgrid[0:h, 0:w]; d = "_dark" in f
    a = np.zeros((h, w, 3), np.uint8); m = ((x + y) // 12) % 2 == 0
    a[m] = (230, 230, 230); a[~m] = (20, 120, 60) if d else (40, 90, 200); Image.fromarray(a).save(f)
