# SPDX-License-Identifier: GPL-3.0-or-later
"""Plasma Style: the shape of panels, popups, tooltips, task buttons and list highlights.

Colours are never written here. Every shape carries a ColorScheme-* class and Plasma fills in the
colour of the active scheme, so one drawing serves dark, light and every accent.
The signature is the ring: a 2 px frame around each surface, like a display bezel.
Files that are not listed in files() fall back to Breeze one by one; that is a Plasma feature.
"""
import math
from palette import TOKENS

SH = TOKENS["shape"]
POS = ("topleft", "top", "topright", "left", "center", "right", "bottomleft", "bottom", "bottomright")
CLASSES = ("Text", "Background", "Highlight", "HighlightedText", "Frame", "PositiveText", "NeutralText", "NegativeText",
           "ButtonFocus", "ButtonHover", "HeaderBackground", "ViewBackground", "TooltipBackground", "TooltipText")


def n(v):
    return f"{v:.3f}".rstrip("0").rstrip(".")


class Sheet:
    """Lays elements out on a canvas. Position is irrelevant to Plasma; ids and sizes matter."""

    def __init__(self):
        self.out, self.y = [], 8
        self.defs = []

    def cell(self, height):
        y = self.y
        self.y += height + 8
        return y

    def add(self, s):
        self.out.append(s)

    def hint(self, name, w, h):
        y = self.cell(h)
        self.add(f'<rect id="{name}" x="8" y="{y}" width="{n(w)}" height="{n(h)}" fill="#f0f"/>')

    def hints(self, prefix, kind, v):
        """v: one number, or (top, right, bottom, left)."""
        t, r, b, l = (v,) * 4 if isinstance(v, (int, float)) else v
        p = f"{prefix}-" if prefix else ""
        for side, size in (("top", t), ("bottom", b)):
            self.hint(f"{p}hint-{side}-{kind}", 4, size or 1e-6)
        for side, size in (("right", r), ("left", l)):
            self.hint(f"{p}hint-{side}-{kind}", size or 1e-6, 4)

    def svg(self):
        css = "".join(f".ColorScheme-{c}{{color:#888888;}}" for c in CLASSES)
        return (f'<svg xmlns="http://www.w3.org/2000/svg" version="1.1" width="320" height="{self.y}" viewBox="0 0 320 {self.y}">\n'
                f'<defs>\n<style id="current-color-scheme" type="text/css">{css}</style>\n' + "\n".join(self.defs) + "</defs>\n"
                + "\n".join(self.out) + "\n</svg>\n")


def attr(cls, opacity):
    return f'class="ColorScheme-{cls}" fill="currentColor"' + (f' fill-opacity="{n(opacity)}"' if opacity < 1 else "")


def quarter(x, y, r, corner):
    """Filled quarter disc whose bounding box is (x, y, r, r), rounded at `corner`."""
    k = r
    return {
        "topleft": f"M{n(x)} {n(y+k)}A{r} {r} 0 0 1 {n(x+k)} {n(y)}V{n(y+k)}Z",
        "topright": f"M{n(x)} {n(y)}A{r} {r} 0 0 1 {n(x+k)} {n(y+k)}H{n(x)}Z",
        "bottomright": f"M{n(x+k)} {n(y)}A{r} {r} 0 0 1 {n(x)} {n(y+k)}V{n(y)}Z",
        "bottomleft": f"M{n(x+k)} {n(y+k)}A{r} {r} 0 0 1 {n(x)} {n(y)}H{n(x+k)}Z",
    }[corner]


def arc_ring(x, y, r, w, corner):
    """Quarter ring of width w inside the same bounding box as quarter()."""
    i = r - w
    return {
        "topleft": f"M{n(x)} {n(y+r)}A{r} {r} 0 0 1 {n(x+r)} {n(y)}V{n(y+w)}A{i} {i} 0 0 0 {n(x+w)} {n(y+r)}Z",
        "topright": f"M{n(x)} {n(y)}A{r} {r} 0 0 1 {n(x+r)} {n(y+r)}H{n(x+r-w)}A{i} {i} 0 0 0 {n(x)} {n(y+w)}Z",
        "bottomright": f"M{n(x+r)} {n(y)}A{r} {r} 0 0 1 {n(x)} {n(y+r)}V{n(y+r-w)}A{i} {i} 0 0 0 {n(x+r-w)} {n(y)}Z",
        "bottomleft": f"M{n(x+r)} {n(y+r)}A{r} {r} 0 0 1 {n(x)} {n(y)}H{n(x+w)}A{i} {i} 0 0 0 {n(x+r)} {n(y+r-w)}Z",
    }[corner]


def frame(s, prefix, r, layers, ring=None, mid=32, mask=False):
    """Nine-slice rounded rectangle.

    layers: [(class, opacity)] fills painted bottom to top; ring: (class, opacity, width)."""
    y0 = s.cell(2 * r + mid + 8)
    x0 = 8
    gx = {"left": x0, "": x0 + r + 2, "right": x0 + r + mid + 4}
    gy = {"top": y0, "": y0 + r + 2, "bottom": y0 + r + mid + 4}
    for pos in POS:
        v = "top" if pos.startswith("top") else "bottom" if pos.startswith("bottom") else ""
        h = "left" if pos.endswith("left") else "right" if pos.endswith("right") else ""
        x, y = gx[h], gy[v]
        w, hh = (r if h else mid), (r if v else mid)
        body = []
        for cls, op in layers:
            a = 'fill="#000000"' if mask else attr(cls, op)
            d = quarter(x, y, r, pos) if h and v else f"M{n(x)} {n(y)}h{n(w)}v{n(hh)}h{n(-w)}z"
            body.append(f'<path {a} d="{d}"/>')
        if ring and pos != "center":
            cls, op, rw = ring
            if h and v:
                d = arc_ring(x, y, r, rw, pos)
            elif v:
                d = f"M{n(x)} {n(y if v == 'top' else y + r - rw)}h{mid}v{rw}h-{mid}z"
            else:
                d = f"M{n(x if h == 'left' else x + r - rw)} {n(y)}h{rw}v{mid}h-{rw}z"
            body.append(f'<path {attr(cls, op)} d="{d}"/>')
        s.add(f'<g id="{prefix + "-" if prefix else ""}{pos}">{"".join(body)}</g>')


def shadow(s, r, size, strength, name="shadow"):
    """Soft shadow tiles. The part under the surface is cut out, so translucent surfaces stay clean."""
    R, mid = size + r, 32
    stops = []
    for i in range(0, 11):
        f = i / 10
        stops.append((f, strength * (1 - f) ** 2.2))
    lin = "".join(f'<stop offset="{n(f)}" stop-color="#000000" stop-opacity="{n(o)}"/>' for f, o in stops)
    rad = "".join(f'<stop offset="{n((r + f * size) / R)}" stop-color="#000000" stop-opacity="{n(o)}"/>' for f, o in stops)
    y0 = s.cell(2 * R + mid + 8)
    X = {"left": 8, "": 8 + R + 2, "right": 8 + R + mid + 4}
    Y = {"top": y0, "": y0 + R + 2, "bottom": y0 + R + mid + 4}
    for pos in POS:
        v = "top" if pos.startswith("top") else "bottom" if pos.startswith("bottom") else ""
        h = "left" if pos.endswith("left") else "right" if pos.endswith("right") else ""
        x, y, gid = X[h], Y[v], f"g-{name}-{pos}"
        if pos == "center":
            s.add(f'<rect id="{name}-center" x="{x}" y="{y}" width="{mid}" height="{mid}" fill="#000000" fill-opacity="0"/>')
            continue
        box_w, box_h = (R if h else mid), (R if v else mid)
        blank = f'<rect x="{x}" y="{y}" width="{box_w}" height="{box_h}" fill="#000000" fill-opacity="0"/>'
        if h and v:
            cx, cy = (x + R if h == "left" else x), (y + R if v == "top" else y)
            s.defs.append(f'<radialGradient id="{gid}" gradientUnits="userSpaceOnUse" cx="{cx}" cy="{cy}" r="{R}">{rad}</radialGradient>')
            d = arc_ring(x, y, R, size, pos)
        else:
            if v:
                a, b = (y + size, y) if v == "top" else (y + r, y + R)
                s.defs.append(f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="{a}" y2="{b}">{lin}</linearGradient>')
                d = f"M{x} {y if v == 'top' else y + r}h{mid}v{size}h-{mid}z"
            else:
                a, b = (x + size, x) if h == "left" else (x + r, x + R)
                s.defs.append(f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" y1="0" y2="0" x1="{a}" x2="{b}">{lin}</linearGradient>')
                d = f"M{x if h == 'left' else x + r} {y}h{size}v{mid}h-{size}z"
        s.add(f'<g id="{name}-{pos}">{blank}<path fill="url(#{gid})" d="{d}"/></g>')


RING = ("Text", .17, SH["ring"])


def surface(opacity, cls="Background", margin=6, r=None, panel=False, strength=.34, inset=0):
    s, r = Sheet(), r or SH["radius"]
    frame(s, "", r, [(cls, opacity)], RING)
    frame(s, "mask", r, [(cls, 1)], mask=True)
    shadow(s, r, SH["shadow"], strength)
    s.hints("", "margin", margin)
    s.hints("", "inset", inset)
    s.hints("shadow", "margin", SH["shadow"])
    s.hint("hint-stretch-borders", 4, 4)
    if panel:
        y = s.cell(32)
        s.add(f'<rect id="thick-center" x="8" y="{y}" width="32" height="32" fill="#000000" fill-opacity="0"/>')
        s.hints("thick", "margin", 6)
    return s.svg()


def desktop_widget():
    """Widgets on the desktop draw their own shadow inside the item, hence the inset."""
    s, r = Sheet(), SH["radius"]
    frame(s, "", r, [("Background", .94)], RING)
    s.hints("", "margin", r + 2)
    s.hint("hint-stretch-borders", 4, 4)
    return s.svg()


def slab(s, prefix, r, tint, bar, edge, thick=3, mid=26):
    """Task button: a quiet rounded plate with a bar on the screen-edge side, like a card in its slot."""
    y0 = s.cell(2 * r + mid + 8)
    X = {"left": 8, "": 8 + r + 2, "right": 8 + r + mid + 4}
    Y = {"top": y0, "": y0 + r + 2, "bottom": y0 + r + mid + 4}
    for pos in POS:
        v = "top" if pos.startswith("top") else "bottom" if pos.startswith("bottom") else ""
        h = "left" if pos.endswith("left") else "right" if pos.endswith("right") else ""
        x, y = X[h], Y[v]
        w, hh = (r if h else mid), (r if v else mid)
        cls, op = tint
        d = quarter(x, y, r, pos) if h and v else f"M{x} {y}h{w}v{hh}h-{w}z"
        body = [f'<rect x="{x}" y="{y}" width="{w}" height="{hh}" fill="#000000" fill-opacity="0"/>', f'<path {attr(cls, op)} d="{d}"/>' if op else ""]
        if bar and edge in pos and pos == edge:
            bc, bo = bar
            if v:
                by = y + r - thick if v == "bottom" else y
                body.append(f'<path {attr(bc, bo)} d="M{x} {by}h{mid}v{thick}h-{mid}z"/>')
            else:
                bx = x + r - thick if h == "right" else x
                body.append(f'<path {attr(bc, bo)} d="M{bx} {y}h{thick}v{mid}h-{thick}z"/>')
        s.add(f'<g id="{prefix}-{pos}">{"".join(body)}</g>')


def tasks():
    s, r = Sheet(), SH["task_radius"]
    states = {
        "normal": (("Text", .06), ("Text", .38)), "hover": (("Text", .13), ("Text", .6)),
        "focus": (("Text", .15), ("Highlight", 1)), "minimized": (("Text", 0), ("Text", .22)),
        "attention": (("NeutralText", .22), ("NeutralText", 1)), "progress": (("PositiveText", .32), None),
    }
    for where, edge in (("", "bottom"), ("north-", "top"), ("west-", "left"), ("east-", "right")):
        for name, (tint, bar) in states.items():
            slab(s, where + name, r, tint, bar, edge)
            s.hints(where + name, "margin", 4)
    for d, pts in (("top", "0,6 10,6 5,1"), ("bottom", "0,1 10,1 5,6"), ("left", "6,0 6,10 1,5"), ("right", "1,0 1,10 6,5")):
        y = s.cell(12)
        dx, dy = (8, y)
        p = " ".join(f"{int(a) + dx},{int(b) + dy}" for a, b in (q.split(",") for q in pts.split()))
        s.add(f'<g id="group-expander-{d}"><rect x="{dx}" y="{dy}" width="10" height="10" fill="#000000" fill-opacity="0"/>'
              f'<polygon class="ColorScheme-Highlight" fill="currentColor" points="{p}"/></g>')
    return s.svg()


def viewitem():
    s, r = Sheet(), SH["item_radius"]
    frame(s, "normal", r, [("Text", 0)])
    frame(s, "hover", r, [("Text", .09)])
    frame(s, "selected", r, [("Highlight", .24)], ("Highlight", .95, 2))
    frame(s, "selected+hover", r, [("Highlight", .34)], ("Highlight", 1, 2))
    s.hint("hint-stretch-borders", 4, 4)
    return s.svg()


def heading():
    """Header and footer bands inside popups; they share the popup's corner radius."""
    s, r, mid, op = Sheet(), SH["radius"], 32, .05
    for name in ("header", "footer"):
        y0 = s.cell(2 * r + mid + 8)
        X = {"left": 8, "": 8 + r + 2, "right": 8 + r + mid + 4}
        Y = {"top": y0, "": y0 + r + 2, "bottom": y0 + r + mid + 4}
        for pos in POS:
            v = "top" if pos.startswith("top") else "bottom" if pos.startswith("bottom") else ""
            h = "left" if pos.endswith("left") else "right" if pos.endswith("right") else ""
            x, y, w, hh = X[h], Y[v], (r if h else mid), (r if v else mid)
            rounded = h and v == ("top" if name == "header" else "bottom")
            d = quarter(x, y, r, pos) if rounded else f"M{x} {y}h{w}v{hh}h-{w}z"
            line = ""
            if v == ("bottom" if name == "header" else "top"):
                ly = y + r - 1 if name == "header" else y
                line = f'<path {attr("Text", .12)} d="M{x} {ly}h{w}v1h-{w}z"/>'
            s.add(f'<g id="{name}-{pos}"><path {attr("Text", op)} d="{d}"/>{line}</g>')
    s.hints("", "margin", 6)
    s.hint("hint-stretch-borders", 5, 5)
    return s.svg()


def files(variant):
    """File name -> drawing. The variants differ only in how dark their shadows are."""
    k = 1 if variant == "dark" else .42
    return {
        "widgets/panel-background.svg": lambda: surface(.90, margin=4, panel=True, strength=.34 * k),
        "solid/widgets/panel-background.svg": lambda: surface(1, margin=4, panel=True, strength=.34 * k),
        "dialogs/background.svg": lambda: surface(.94, margin=6, strength=.42 * k),
        "solid/dialogs/background.svg": lambda: surface(1, margin=6, strength=.42 * k),
        "widgets/tooltip.svg": lambda: surface(.96, margin=6, r=8, strength=.34 * k),
        "solid/widgets/tooltip.svg": lambda: surface(1, margin=6, r=8, strength=.34 * k),
        "widgets/background.svg": desktop_widget,
        "solid/widgets/background.svg": lambda: surface(1, margin=SH["radius"] + 2, strength=.3 * k),
        "widgets/tasks.svg": tasks,
        "widgets/viewitem.svg": viewitem,
        "widgets/plasmoidheading.svg": heading,
    }
