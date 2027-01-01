# SPDX-License-Identifier: GPL-3.0-or-later
"""Colour maths and the resolved palette (tokens + derived accent shades)."""
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOKENS = json.loads((ROOT / "src/tokens.json").read_text())
VERSION = (ROOT / "VERSION").read_text().strip()
VARIANTS = ("dark", "light")
ACCENTS = tuple(TOKENS["accents"])
DEFAULT_ACCENT = TOKENS["default_accent"]


def rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def hexa(c):
    return "#" + "".join(f"{max(0, min(255, round(v))):02x}" for v in c)


def mix(a, b, t):
    """a moved toward b by t (0..1)."""
    return hexa(x + (y - x) * t for x, y in zip(rgb(a), rgb(b)))


def luminance(h):
    def lin(v):
        v /= 255
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (lin(v) for v in rgb(h))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a, b):
    la, lb = sorted((luminance(a), luminance(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def qgray(h):
    """Qt's qGray(): Plasma calls a scheme dark when this is below 192."""
    r, g, b = rgb(h)
    return (r * 11 + g * 16 + b * 5) // 32


def _to_oklch(h):
    r, g, b = [(v / 255) for v in rgb(h)]
    r, g, b = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in (r, g, b)]
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    return L, math.hypot(A, B), math.atan2(B, A)


def _from_oklch(L, C, H):
    for _ in range(60):  # pull chroma in until the colour fits sRGB
        A, B = C * math.cos(H), C * math.sin(H)
        l = (L + 0.3963377774 * A + 0.2158037573 * B) ** 3
        m = (L - 0.1055613458 * A - 0.0638541728 * B) ** 3
        s = (L - 0.0894841775 * A - 1.2914855480 * B) ** 3
        lin = (4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
               -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
               -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
        if all(-0.0005 <= v <= 1.0005 for v in lin):
            break
        C *= 0.96
    lin = [max(0, min(1, v)) for v in lin]
    return hexa(255 * (12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055) for v in lin)


def shade(h, dL):
    L, C, H = _to_oklch(h)
    return _from_oklch(max(0, min(1, L + dL)), C, H)


def until(h, backgrounds, ratio, darker):
    """Same hue, lightness moved in small steps until it reaches `ratio` on every background."""
    L, C, H = _to_oklch(h)
    while min(contrast(_from_oklch(L, C, H), b) for b in backgrounds) < ratio and 0 < L < 1:
        L += -0.004 if darker else 0.004
    return _from_oklch(L, C, H)


def palette(variant, accent=DEFAULT_ACCENT):
    p = dict(TOKENS[variant])
    base = TOKENS["accents"][accent]
    bgs = [p[k] for k in ("view", "viewAlt", "window", "windowAlt", "header", "button", "tooltip")]
    p["accent"] = base                                                   # fills: selection, slabs, artwork
    p["onAccent"] = "#17100d" if accent == "orange" else "#141416"       # text on an accent fill
    p["accentLine"] = until(base, bgs, 3.05, variant == "light")         # focus rings, hover outlines
    p["accentText"] = until(base, bgs, 4.55, variant == "light")         # links, active text
    p["variant"], p["accentName"] = variant, accent
    return p
