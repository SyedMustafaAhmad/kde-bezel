"""zoom.py OUT SCALE FACTOR IMG:x,y,w,h[:label]... - nearest-neighbour enlargements side by side; coordinates are pixels."""
import sys
from PIL import Image, ImageDraw
out, f = sys.argv[1], int(sys.argv[2]); t = []
for a in sys.argv[3:]:
    p, r, *l = a.split(":"); x, y, w, h = map(int, r.split(",")); im = Image.open(p).convert("RGB")
    if x < 0: x += im.width
    if y < 0: y += im.height
    c = im.crop((x, y, x+w, y+h)).resize((w*f, h*f), 0); q = Image.new("RGB", (w*f, h*f+18), "white"); q.paste(c, (0, 18)); ImageDraw.Draw(q).text((3, 3), (l or [p.split('/')[-1]])[0], fill="black"); t.append(q)
W = sum(i.width+6 for i in t); H = max(i.height for i in t); o = Image.new("RGB", (W, H), "#888"); x = 0
for i in t: o.paste(i, (x, 0)); x += i.width+6
o.save(out)
