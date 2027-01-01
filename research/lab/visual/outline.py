"""outline.py IMG X Y DX DY N - prints N pixels from (X,Y) in direction (DX,DY): shows how many pixels an outline takes."""
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB"); x, y, dx, dy, n = map(int, sys.argv[2:7])
if x < 0: x += im.width
if y < 0: y += im.height
print(" ".join("%02x%02x%02x" % im.getpixel((x+dx*i, y+dy*i)) for i in range(n)))
