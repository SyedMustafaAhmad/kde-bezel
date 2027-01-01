# SPDX-FileCopyrightText: Bezel contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""The Bezel mark and the wallpaper, drawn from the palette.

Wallpaper: an exploded laptop in isometric view: chassis, board, deck, glass, and the coloured bezel on top.
Each aspect class is composed on its own and written as an SVG, which Plasma renders at the screen's own pixel
size. Only features Qt's SVG renderer supports are used: flat paths, strokes, opacity. No gradients, clips, filters.
"""
import math
from shapely.geometry import Polygon, MultiPoint, box
from shapely.affinity import translate
from palette import mix, palette

# name -> (width, height, scale of the scene relative to the short edge, vertical spread)
SIZES = {
    "3840x2560": (1.00, 1.00),   # 3:2    Laptop 13
    "3840x2400": (1.00, 1.00),   # 16:10  Laptop 12 and 16
    "3840x2160": (1.00, .98),    # 16:9
    "5120x2160": (1.02, .98),    # 21:9
    "7680x2160": (1.04, .98),    # 32:9
    "3200x2400": (.98, 1.02),    # 4:3
    "2160x3840": (1.00, 1.32),   # 9:16 portrait
    "2400x3600": (1.00, 1.22),   # 2:3 and 10:16 portrait
}


def n(v):
    return f"{v:.1f}".rstrip("0").rstrip(".")


def path(geom):
    polys = geom.geoms if hasattr(geom, "geoms") else [geom]
    d = []
    for g in polys:
        if g.is_empty or g.geom_type != "Polygon":
            continue
        for ring in (g.exterior, *g.interiors):
            pts = list(ring.coords)[:-1]
            d.append("M" + "L".join(f"{n(x)} {n(y)}" for x, y in pts) + "Z")
    return "".join(d)


def rrect(x, y, w, h, r, steps=7):
    """Rounded rectangle as a polygon, in plan coordinates."""
    pts = []
    for cx, cy, a0 in ((x + w - r, y + r, -90), (x + w - r, y + h - r, 0), (x + r, y + h - r, 90), (x + r, y + r, 180)):
        for i in range(steps + 1):
            a = math.radians(a0 + 90 * i / steps)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return Polygon(pts)


class Scene:
    """Plan units are roughly millimetres on a 300 x 200 laptop; z is height."""

    def __init__(self, w, h, scale, cx, cy):
        self.w, self.h, self.k, self.cx, self.cy, self.out = w, h, scale, cx, cy, []

    def pt(self, x, y, z=0):
        x, y = x - 150, y - 100
        return self.cx + (x - y) * .8660 * self.k, self.cy + (x + y) * .5 * self.k - z * self.k

    def project(self, poly, z=0):
        f = lambda ring: [self.pt(x, y, z) for x, y in ring.coords]
        return Polygon(f(poly.exterior), [f(i) for i in poly.interiors])

    def fill(self, geom, colour, opacity=1.0):
        o = f' fill-opacity="{opacity:.3f}"' if opacity < 1 else ""
        self.out.append(f'<path fill="{colour}"{o} fill-rule="evenodd" d="{path(geom)}"/>')

    def line(self, a, b, colour, width, opacity=1.0, dash=None):
        (x1, y1), (x2, y2) = a, b
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.out.append(f'<path fill="none" stroke="{colour}" stroke-width="{n(width)}" stroke-opacity="{opacity:.2f}" stroke-linecap="round"{d} d="M{n(x1)} {n(y1)}L{n(x2)} {n(y2)}"/>')

    def slab(self, poly, z, t, top, left, right, opacity=1.0):
        """Extruded plate with one light: top face, left wall, right wall."""
        outer = Polygon(poly.exterior)
        up, low = self.project(outer, z + t), self.project(outer, z)
        hull = MultiPoint(list(up.exterior.coords) + list(low.exterior.coords)).convex_hull
        holes = [self.project(Polygon(i), z + t).intersection(self.project(Polygon(i), z)) for i in poly.interiors]
        body = hull
        for h in holes:
            body = body.difference(h)
        x0, y0, x1, y1 = hull.bounds
        split = max(low.exterior.coords, key=lambda c: c[1])[0]
        self.fill(body.intersection(box(x0 - 1, y0 - 1, split, y1 + 1)), left, opacity)
        self.fill(body.intersection(box(split, y0 - 1, x1 + 1, y1 + 1)), right, opacity)
        for i, h in zip(poly.interiors, holes):   # inner walls of an opening
            inner = self.project(Polygon(i), z + t).difference(h)
            self.fill(inner, left, opacity)
        self.fill(self.project(poly, z + t), top, opacity)


def wallpaper(size, variant, accent, bare=False):
    """bare: only the laptop, on a transparent ground, cropped (used on the website)."""
    W, H = (int(v) for v in size.split("x"))
    zoom, spread = SIZES[size]
    p = palette(variant, accent)
    dark = variant == "dark"
    short = min(W, H)
    acc = p["accent"]
    bg = "#17171a" if dark else "#e4e7eb"
    gap = 62 * spread
    top = -50 + 3.72 * gap                        # height of the uppermost part
    k = min(short * .00176 * zoom, H * .80 / (250 + top + 58))
    s = Scene(W, H, k, W / 2, H / 2 + k * (top - 52) / 2)
    s.out.append(f'<rect width="{W}" height="{H}" fill="{bg}"/>')

    if bare:
        s.out.clear()
    # Ground: a field of empty module slots, fading out in three flat steps.
    step, half = 62, 27
    span = int((W / k / .866 + H / k / .5) / step / 2) + 2
    reach = math.hypot(W, H) / 2
    tones = [mix(bg, "#ffffff" if dark else "#9aa3b0", a) for a in ((.060, .042, .026) if dark else (.20, .135, .075))]
    rows = {0: [], 1: [], 2: []}
    for i in range(-span, span + 1):
        for j in range(-span, span + 1):
            cx, cy = 150 + i * step, 100 + j * step
            px, py = s.pt(cx, cy, -58)
            if not (-90 * k < px < W + 90 * k and -60 * k < py < H + 60 * k):
                continue
            d = math.hypot((px - s.cx) / reach, (py - s.cy) / reach * 1.25)
            if d > 1.15:
                continue
            outer = rrect(cx - half, cy - half, 2 * half, 2 * half, 8, 4)
            inner = rrect(cx - half + 2.2, cy - half + 2.2, 2 * half - 4.4, 2 * half - 4.4, 6, 4)
            rows[0 if d < .38 else 1 if d < .72 else 2].append(path(s.project(Polygon(outer.exterior.coords, [inner.exterior.coords]), -58)))
    for lvl, paths in rows.items():
        if paths and not bare:
            s.out.append(f'<path fill="{tones[lvl]}" fill-rule="evenodd" d="{"".join(paths)}"/>')
    # Soft contact shadow in three flat steps.
    for grow, op in ((34, .10), (20, .12), (8, .16)):
        s.fill(s.project(rrect(-grow, -grow, 300 + 2 * grow, 200 + 2 * grow, 14 + grow), -58), "#000000" if dark else "#3b4350", op if dark else op * .55)

    metal = ("#4a4a51", "#2c2c31", "#37373d") if dark else ("#fbfbfc", "#b9bfc8", "#d3d8de")
    board = ("#26262a", "#131315", "#1b1b1e") if dark else ("#c9ced6", "#969da8", "#aeb5bf")
    chip = ("#3b3b42", "#1b1b1e", "#28282c") if dark else ("#e9ecef", "#a4abb6", "#c0c6cf")
    deck = ("#37373d", "#1e1e21", "#29292d") if dark else ("#eef0f3", "#a9b0ba", "#c6ccd4")
    key = "#222226" if dark else "#ffffff"
    accent3 = (acc, mix(acc, "#000000", .42), mix(acc, "#000000", .24))

    # Guide lines of the exploded view, behind everything.
    zs = [-50, -50 + gap, -50 + 2 * gap, -50 + 3 * gap, -50 + 3.72 * gap]
    guide = mix(bg, p["text"], .5)
    for x, y in ((8, 8), (292, 8), (8, 192), (292, 192)):
        s.line(s.pt(x, y, zs[0]), s.pt(x, y, zs[4]), guide, 1.1 * k, .55, f"{n(3.2 * k)} {n(5 * k)}")

    # 1. Chassis tray with expansion cards sliding in from both sides; one of them is the accent.
    for x0, cards in ((-46, (26, 66)), (300 + 14, (26, 66))):
        for i, y0 in enumerate(cards):
            c = accent3 if (x0 > 0 and i == 1) else metal
            s.slab(rrect(x0, y0, 32, 30, 4), zs[0] + 2, 8, *c)
    s.slab(rrect(0, 0, 300, 200, 13), zs[0], 11, *metal)
    s.fill(s.project(rrect(9, 9, 282, 182, 8), zs[0] + 11), mix(metal[0], metal[1], .55))

    # 2. Board, battery, fan, memory.
    z = zs[1]
    s.slab(rrect(14, 12, 272, 88, 7), z, 3, *board)
    s.slab(rrect(14, 112, 272, 74, 7), z, 6, *chip)
    for i in range(1, 4):
        a = s.pt(14 + 68 * i, 117, z + 6); b = s.pt(14 + 68 * i, 181, z + 6)
        s.line(a, b, board[0], 1.5 * k)
    s.slab(rrect(112, 26, 52, 52, 5), z + 3, 5, *chip)
    s.slab(rrect(124, 38, 28, 28, 3), z + 8, 2, *accent3)
    for y0 in (24, 46):
        s.slab(rrect(184, y0, 78, 14, 2), z + 3, 4, *chip)
    fan = [(58 + 33 * math.cos(math.radians(a)), 56 + 33 * math.sin(math.radians(a))) for a in range(0, 360, 9)]
    s.slab(Polygon(fan), z + 3, 6, *chip)
    hub = [(58 + 11 * math.cos(math.radians(a)), 56 + 11 * math.sin(math.radians(a))) for a in range(0, 360, 15)]
    for a in range(0, 360, 30):
        r0, r1 = 14, 30
        s.line(s.pt(58 + r0 * math.cos(math.radians(a)), 56 + r0 * math.sin(math.radians(a)), z + 9),
               s.pt(58 + r1 * math.cos(math.radians(a + 24)), 56 + r1 * math.sin(math.radians(a + 24)), z + 9), board[1], 1.6 * k, .9)
    s.fill(s.project(Polygon(hub), z + 9), board[0])

    # 3. Keyboard deck.
    z = zs[2]
    s.slab(rrect(0, 0, 300, 200, 13), z, 5, *deck)
    keys = []
    for r in range(5):
        x, y = 20, 16 + r * 19
        widths = ([17] * 14 if r == 0 else [25] + [17] * 11 + [26] if r in (1, 3) else [21] + [17] * 11 + [30] if r == 2 else [17, 17, 17, 22, 84, 22, 17, 17, 17])
        total = sum(widths) + 2.5 * (len(widths) - 1)
        f = 260 / total
        for w in widths:
            keys.append(path(s.project(rrect(x, y, w * f, 16, 2.6, 3), z + 5)))
            x += (w + 2.5) * f
    s.out.append(f'<path fill="{key}" d="{"".join(keys)}"/>')
    s.fill(s.project(rrect(96, 122, 108, 66, 5), z + 5), mix(deck[0], "#000000" if dark else "#9aa3b0", .22))

    # 4. Glass: translucent, so the structure stays visible.
    z = zs[3]
    s.slab(rrect(3, 3, 294, 194, 11), z, 2.4, "#ffffff", "#ffffff", "#ffffff", .10 if dark else .30)
    edge = Polygon(rrect(3, 3, 294, 194, 11).exterior.coords, [rrect(4.4, 4.4, 291.2, 191.2, 10).exterior.coords])
    s.fill(s.project(edge, z + 2.4), "#ffffff", .30 if dark else .85)
    for a, b in ((60, 118), (134, 150)):    # two flat reflections
        s.fill(s.project(Polygon([(a + 70, 4.4), (b + 70, 4.4), (b - 42, 195.6), (a - 42, 195.6)]), z + 2.4), "#ffffff", .055 if dark else .25)

    # 5. The bezel: the part you swap.
    bez = Polygon(rrect(0, 0, 300, 200, 14, 10).exterior.coords, [rrect(13, 12, 274, 174, 6, 6).exterior.coords])
    s.slab(bez, zs[4], 6, *accent3)
    hi = Polygon(rrect(0, 0, 300, 200, 14, 10).exterior.coords, [rrect(1.5, 1.5, 297, 197, 12.6, 10).exterior.coords])
    s.fill(s.project(hi, zs[4] + 6), "#ffffff", .30)

    view = f"{n(W/2 - 258*k)} {n(H*.085)} {n(516*k)} {n(H*.86)}" if bare else f"0 0 {W} {H}"
    dim = "" if bare else f' width="{W}" height="{H}"'
    return f'<svg xmlns="http://www.w3.org/2000/svg"{dim} viewBox="{view}">\n' + "\n".join(s.out) + "\n</svg>\n"


def mark(frame="#f2f2f4", accent="#ff7447", size=64, classes=False, ground=None):
    """The mark: a screen frame and, lifting off it, the bezel. Original; deliberately not a gear."""
    def ring(x, y, w, h, r, t):
        i = r - t
        return (f"M{x+r} {y}H{x+w-r}A{r} {r} 0 0 1 {x+w} {y+r}V{y+h-r}A{r} {r} 0 0 1 {x+w-r} {y+h}H{x+r}A{r} {r} 0 0 1 {x} {y+h-r}V{y+r}A{r} {r} 0 0 1 {x+r} {y}Z"
                f"M{x+r} {y+t}A{i} {i} 0 0 0 {x+t} {y+r}V{y+h-r}A{i} {i} 0 0 0 {x+r} {y+h-t}H{x+w-r}A{i} {i} 0 0 0 {x+w-t} {y+h-r}V{y+r}A{i} {i} 0 0 0 {x+w-r} {y+t}Z")
    style = ""
    fa, aa = f'fill="{frame}"', f'fill="{accent}"'
    if classes:
        style = f'<defs><style id="current-color-scheme" type="text/css">.ColorScheme-Text{{color:{frame};}}.ColorScheme-Highlight{{color:{accent};}}</style></defs>'
        fa, aa = 'class="ColorScheme-Text" fill="currentColor"', 'class="ColorScheme-Highlight" fill="currentColor"'
    g = f'<rect width="64" height="64" rx="15" fill="{ground}"/><g transform="translate(9.6 9.6) scale(.7)">' if ground else "<g>"
    # back: the display with its foot line; front: the accent frame, offset up and right; a gap keeps them apart
    back = f'<path {fa} fill-rule="evenodd" d="M12 20H11A7 7 0 0 0 4 27V49A7 7 0 0 0 11 56H41A7 7 0 0 0 48 49V48H42V49A1 1 0 0 1 41 50H11A1 1 0 0 1 10 49V27A1 1 0 0 1 11 26H12Z"/>'
    front = f'<path {aa} fill-rule="evenodd" d="{ring(16, 8, 44, 36, 7, 6)}"/>'
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 64 64">{style}{g}{back}{front}</g></svg>\n')
