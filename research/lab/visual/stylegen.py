"""stylegen.py - generator for crude TEST Plasma Styles. Frames are plain nine-patches: radius R, outline S."""
import json, os
CSS = """<style type="text/css" id="current-color-scheme">.ColorScheme-Text{color:#232629}.ColorScheme-Background{color:#eff0f1}.ColorScheme-Highlight{color:#3daee9}.ColorScheme-ButtonBackground{color:#fcfcfc}.ColorScheme-ViewBackground{color:#fff}</style>"""
FOUR = ["widgets/panel-background", "dialogs/background", "widgets/background", "widgets/tooltip"]
L = 32                                            # length of the stretchable/tiled middle part
def corner(cx, cy, r, sx, sy):                    # filled quarter disc; (sx,sy) points from the disc centre to the corner
    return f"M {cx},{cy} L {cx+sx*r},{cy} A {r},{r} 0 0 {1 if sx*sy>0 else 0} {cx},{cy+sy*r} Z"
def ring(cx, cy, r, s, sx, sy):
    i = r - s; f = 1 if sx*sy > 0 else 0
    return f"M {cx+sx*r},{cy} A {r},{r} 0 0 {f} {cx},{cy+sy*r} L {cx},{cy+sy*i} A {i},{i} 0 0 {1-f} {cx+sx*i},{cy} Z"
def frame(prefix, x, y, r, s, fill="Background", fo=.85, line="Text", lo=.6, parts=True, margin=None, tilehint=False):
    """nine-patch at (x,y): fill colour class with opacity fo, outline colour class with opacity lo"""
    P = prefix; o = []; e = r + L
    F = f'class="ColorScheme-{fill}" style="fill:currentColor;fill-opacity:{fo}"'; S = f'class="ColorScheme-{line}" style="fill:currentColor;stroke:none;fill-opacity:{lo}"'
    def g(name, *c): o.append(f'<g id="{P}{name}">' + "".join(c) + "</g>")
    def R(a, b, w, h, st): return f'<rect x="{x+a}" y="{y+b}" width="{w}" height="{h}" {st}/>' if w > 0 and h > 0 else ""
    def C(cx, cy, sx, sy): return f'<path d="{corner(x+cx, y+cy, r-s if fo else r, sx, sy)}" {F}/>' + (f'<path d="{ring(x+cx, y+cy, r, s, sx, sy)}" {S}/>' if s else "")
    g("topleft", C(r, r, -1, -1)); g("topright", C(e, r, 1, -1)); g("bottomleft", C(r, e, -1, 1)); g("bottomright", C(e, e, 1, 1))
    g("top", R(r, s, L, r-s, F), R(r, 0, L, s, S)); g("bottom", R(r, e, L, r-s, F), R(r, e+r-s, L, s, S))
    g("left", R(s, r, r-s, L, F), R(0, r, s, L, S)); g("right", R(e, r, r-s, L, F), R(e+r-s, r, s, L, S)); g("center", R(r, r, L, L, F))
    if margin is not None: o.append(margins(P, x, y, *(margin if isinstance(margin, tuple) else (margin,)*4)))
    return "".join(o)
def margins(P, x, y, l, t, r, b, name="margin"):
    return f'<rect id="{P}hint-left-{name}" x="{x}" y="{y-20}" width="{l}" height="2"/><rect id="{P}hint-right-{name}" x="{x}" y="{y-16}" width="{r}" height="2"/><rect id="{P}hint-top-{name}" x="{x+20}" y="{y-20}" width="2" height="{t}"/><rect id="{P}hint-bottom-{name}" x="{x+26}" y="{y-20}" width="2" height="{b}"/>'
def mask(x, y, r):
    e = r+L; o = []
    for n, a, b, w, h in (("top", r, 0, L, r), ("bottom", r, e, L, r), ("left", 0, r, r, L), ("right", e, r, r, L), ("center", r, r, L, L)): o.append(f'<rect id="mask-{n}" x="{x+a}" y="{y+b}" width="{w}" height="{h}"/>')
    for n, cx, cy, sx, sy in (("topleft", r, r, -1, -1), ("topright", e, r, 1, -1), ("bottomleft", r, e, -1, 1), ("bottomright", e, e, 1, 1)): o.append(f'<path id="mask-{n}" d="{corner(x+cx, y+cy, r, sx, sy)}"/>')
    return "".join(o)
def shadow(x, y, r, d=10, a=.35):
    """shadow-* pieces: d px of fading shade OUTSIDE the frame plus r px under it (must be as thick as the frame corner)"""
    t = d + r; e = t + L; o = ["<defs>"]
    for n, c in (("l", 'x1="1" y1="0" x2="0" y2="0"'), ("r", 'x1="0" y1="0" x2="1" y2="0"'), ("t", 'x1="0" y1="1" x2="0" y2="0"'), ("b", 'x1="0" y1="0" x2="0" y2="1"')):
        o.append(f'<linearGradient id="sh{n}" {c}><stop offset="0" stop-color="#000" stop-opacity="{a}"/><stop offset="1" stop-color="#000" stop-opacity="0"/></linearGradient>')
    for n, cx, cy in (("tl", t, t), ("tr", e, t), ("bl", t, e), ("br", e, e)):
        o.append(f'<radialGradient id="sh{n}" gradientUnits="userSpaceOnUse" cx="{x+cx}" cy="{y+cy}" r="{t}"><stop offset="{r/t}" stop-color="#000" stop-opacity="{a}"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient>')
    o.append("</defs>"); N = 'fill="#000" fill-opacity="0.001"'
    def R(a_, b, w, h, f): return f'<rect x="{x+a_}" y="{y+b}" width="{w}" height="{h}" {f}/>'
    o += [f'<g id="shadow-top">{R(t,0,L,d,"fill=%surl(#sht)%s"%(chr(34),chr(34)))}{R(t,d,L,r,N)}</g>', f'<g id="shadow-bottom">{R(t,e,L,r,N)}{R(t,e+r,L,d,"fill=%surl(#shb)%s"%(chr(34),chr(34)))}</g>',
          f'<g id="shadow-left">{R(0,t,d,L,"fill=%surl(#shl)%s"%(chr(34),chr(34)))}{R(d,t,r,L,N)}</g>', f'<g id="shadow-right">{R(e,t,r,L,N)}{R(e+r,t,d,L,"fill=%surl(#shr)%s"%(chr(34),chr(34)))}</g>', f'<g id="shadow-center">{R(t,t,L,L,N)}</g>']
    for n, k, cx, cy, sx, sy in (("topleft", "tl", t, t, -1, -1), ("topright", "tr", e, t, 1, -1), ("bottomleft", "bl", t, e, -1, 1), ("bottomright", "br", e, e, 1, 1)):
        bx = x + (cx - t if sx < 0 else cx); by = y + (cy - t if sy < 0 else cy)
        o.append(f'<g id="shadow-{n}"><rect x="{bx}" y="{by}" width="{t}" height="{t}" {N}/><path d="{ring(x+cx, y+cy, t, d, sx, sy)}" fill="url(#sh{k})"/></g>')
    return "".join(o) + margins("shadow-", x, y-4, d, d, d, d) + margins("shadow-", x+60, y-4, d, d, d, d, "inset")
def svg(body, W=400, H=400): return f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><defs>{CSS}</defs>{body}</svg>\n'
def background(r=12, s=2, opacity=.85, margin=6, line="Highlight", lo=1, thick=None, sh=True):
    b = frame("", 30, 30, r, s, fo=opacity, line=line, lo=lo, margin=margin) + '<rect id="hint-tile-center" x="0" y="0" width="5" height="5"/>' + mask(130, 30, r)
    if thick: b += margins("thick-", 30, 130, *(thick,)*4) + '<rect id="thick-center" x="60" y="130" width="8" height="8"/>'
    if sh: b += shadow(230, 30, r)
    return svg(b)
GEN = {"widgets/panel-background": dict(margin=4, thick=8), "dialogs/background": dict(margin=6), "widgets/background": dict(margin=8), "widgets/tooltip": dict(margin=4)}
def put(d, name, text):
    p = f"{d}/{name}.svg"; os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "w").write(text)
def style(d, id_, files, r=12, s=2, wallpaper=None, extra=None, line="Highlight", lo=1):
    os.makedirs(d, exist_ok=True)
    json.dump({"KPlugin": {"Id": id_, "Name": id_, "Version": "0.1", "License": "CC0-1.0", "Description": "Test material"}, "X-Plasma-API": "5.0"}, open(f"{d}/metadata.json", "w"))
    open(f"{d}/plasmarc", "w").write("[AdaptiveTransparency]\nenabled=true\n" + (f"\n[Wallpaper]\ndefaultWallpaperTheme={wallpaper}\ndefaultFileSuffix=.png\ndefaultWidth=2880\ndefaultHeight=1920\n" if wallpaper else ""))
    for f in files:
        put(d, f, background(r, s, line=line, lo=lo, **GEN[f])); put(d, "solid/" + f, background(r, s, opacity=1, line=line, lo=lo, **GEN[f]))
    for name, text in (extra or {}).items(): put(d, name, text)

# ---------------------------------------------------------------- single widget files (all crude, all R=8)
def grid(items, step=90, cols=8):                # items: (prefix, kwargs) laid out on a grid, each a nine-patch
    o = []
    for n, (p, k) in enumerate(items): o.append(frame(p, 30 + (n % cols) * step, 30 + (n // cols) * step, **k))
    return svg("".join(o) + '<rect id="hint-tile-center" x="0" y="0" width="4" height="4"/>', cols*step+40, (len(items)//cols+1)*step+40)
def el(name, x, y, w, h, c, o=1, r=0): return f'<rect id="{name}" x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" class="ColorScheme-{c}" style="fill:currentColor;fill-opacity:{o}"/>'
def singles(r=8):
    H = dict(r=r, s=2, fill="Highlight", line="Highlight", lo=1); q = {}
    st = {"normal": dict(r=r, s=0, fill="Text", fo=.10), "hover": dict(H, fo=.30), "focus": dict(H, fo=.45), "minimized": dict(r=r, s=0, fill="Text", fo=.03), "attention": dict(r=r, s=2, fill="Text", fo=.5), "progress": dict(H, fo=.6, s=0)}
    it = []
    for d in ("", "north-", "south-", "west-", "east-"): it += [(f"{d}{k}-", dict(v)) for k, v in st.items()]
    # every prefix needs its own margin hints: without them the margin is the corner size (8) and the icons shrink
    it = [(p, dict(k, margin=4)) for p, k in it]; q["widgets/tasks"] = grid(it)
    q["widgets/viewitem"] = grid([("normal-", dict(r=r, s=0, fo=0.001, margin=4)), ("hover-", dict(H, fo=.15, margin=4)), ("selected-", dict(H, fo=.45, margin=4)), ("selected+hover-", dict(H, fo=.6, margin=4))])
    B = dict(r=r, s=2, fill="ButtonBackground", fo=1, line="Text", lo=.5); m = (6, 6, 6, 6)
    q["widgets/button"] = grid([("normal-", dict(B, margin=m)), ("hover-", dict(B, line="Highlight", lo=1, fo=0, margin=m)), ("focus-", dict(B, line="Highlight", lo=1, fo=0, margin=m)), ("pressed-", dict(H, fo=.6, margin=m)), ("shadow-", dict(r=r, s=0, fill="Text", fo=.001, margin=0)),
        ("toolbutton-hover-", dict(H, fo=.25, margin=m)), ("toolbutton-focus-", dict(H, fo=0, margin=m)), ("toolbutton-pressed-", dict(H, fo=.6, margin=m))])
    q["widgets/lineedit"] = grid([("base-", dict(r=r, s=2, fill="ViewBackground", fo=1, line="Text", lo=.5, margin=6)), ("hover-", dict(H, fo=0, margin=0)), ("focus-", dict(H, fo=0, margin=0)), ("focusframe-", dict(H, fo=0, margin=2))])
    q["widgets/plasmoidheading"] = grid([("header-", dict(r=12, s=0, fill="Highlight", fo=.25)), ("footer-", dict(r=12, s=0, fill="Highlight", fo=.25))]).replace("</svg>", margins("", 200, 30, 4, 4, 4, 4) + "</svg>")
    q["widgets/line"] = svg(el("horizontal-line", 10, 10, 30, 2, "Highlight") + el("vertical-line", 50, 10, 2, 30, "Highlight"))
    s = dict(r=3, s=0)
    q["widgets/scrollbar"] = grid([("background-vertical-", dict(s, fill="Text", fo=.1)), ("background-horizontal-", dict(s, fill="Text", fo=.1)), ("slider-", dict(s, fill="Highlight", fo=.8)), ("mouseover-slider-", dict(s, fill="Highlight", fo=1))]).replace("</svg>", '<rect id="hint-scrollbar-size" x="0" y="0" width="10" height="10"/></svg>')
    q["widgets/listitem"] = grid([("normal-", dict(r=r, s=0, fill="Text", fo=.06, margin=6)), ("hover-", dict(H, fo=.2)), ("pressed-", dict(H, fo=.5, margin=6)), ("section-", dict(H, fo=.3, margin=6))]).replace("</svg>", el("separator", 0, 10, 20, 2, "Highlight") + "</svg>")
    q["widgets/tabbar"] = grid([(f"{d}-active-tab-", dict(H, fo=.35, margin=4)) for d in ("north", "south", "west", "east")])
    g = dict(r=3, s=0)
    def knob(n, x, c): return f'<circle id="{n}" cx="{x}" cy="160" r="9" class="ColorScheme-{c}" style="fill:currentColor"/>'
    q["widgets/slider"] = grid([("groove-", dict(g, fill="Text", fo=.3)), ("groove-highlight-", dict(g, fill="Highlight", fo=1))]).replace("</svg>", "".join(knob(f"{o}-slider-{k}", 20 + 24*(4*a+b), c) for a, o in enumerate(("horizontal", "vertical")) for b, (k, c) in enumerate((("handle", "Text"), ("hover", "Highlight"), ("focus", "Highlight")))) + '<rect id="hint-handle-size" x="0" y="0" width="18" height="18"/></svg>')
    q["widgets/bar_meter_horizontal"] = grid([("bar-inactive-", dict(r=4, s=0, fill="Text", fo=.3)), ("bar-active-", dict(r=4, s=0, fill="Highlight", fo=1))]).replace("</svg>", '<rect id="hint-bar-size" x="0" y="0" width="10" height="10"/></svg>')
    return q
def write_singles(d, names=None):
    for n, t in singles().items():
        if not names or n in names: put(d, n, t)
if __name__ == "__main__":
    import sys
    # stylegen.py STYLEDIR [file ...]   add single widget files to an existing style directory ("all" = every one)
    write_singles(sys.argv[1], None if sys.argv[2:] in ([], ["all"]) else sys.argv[2:])
