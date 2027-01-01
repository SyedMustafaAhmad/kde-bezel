#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Turns raw screenshots (tests/scene.sh) and the artwork into docs/img and assets/previews.

    python3 build/pictures.py SCREENSHOT_DIR      expects SCREENSHOT_DIR/{dark,light,wide,tall}/*.png
"""
import io
import sys
from pathlib import Path

import resvg_py
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import artwork
from palette import ACCENTS, ROOT

IMG, PRE = ROOT / "docs/img", ROOT / "assets/previews"


def render(svg, width):
    return Image.open(io.BytesIO(bytes(resvg_py.svg_to_bytes(svg_string=svg, width=width)))).convert("RGBA")


def shrink(src, dst, width, **kw):
    im = Image.open(src).convert("RGB")
    dst.parent.mkdir(parents=True, exist_ok=True)
    im.resize((width, round(im.height * width / im.width)), Image.LANCZOS).save(dst, **kw)


def logos():
    (ROOT / "assets").mkdir(exist_ok=True)
    for name, svg in {"logo-dark": artwork.mark("#f2f2f4"), "logo-light": artwork.mark("#1b1c1f"), "icon": artwork.mark(ground="#1e1e21")}.items():
        (ROOT / f"assets/{name}.svg").write_text(svg)
        (IMG / f"{name}.svg").write_text(svg)
    render(artwork.mark(ground="#1e1e21"), 180).save(IMG / "icon-180.png")


def accents():
    """Seven slices of the same wallpaper, one per bezel colour."""
    w, h, gap = 1680, 520, 6
    out = Image.new("RGB", (w, h), "#0f0f10")
    each = (w - gap * (len(ACCENTS) - 1)) / len(ACCENTS)
    for i, a in enumerate(ACCENTS):
        im = render(artwork.wallpaper("3840x2560", "dark" if i % 2 == 0 else "light", a), 960).convert("RGB")
        x = round(i * (each + gap))
        cw = round(each)
        cx = 505
        out.paste(im.crop((cx - cw // 2, 62, cx - cw // 2 + cw, 62 + h)), (x, 0))
    out.save(IMG / "accents.webp", quality=88)


if __name__ == "__main__":
    IMG.mkdir(parents=True, exist_ok=True)
    logos()
    accents()
    if len(sys.argv) > 1:
        shots = Path(sys.argv[1])
        for v in ("dark", "light"):
            shrink(shots / v / "windows.png", PRE / v / "preview.png", 600, optimize=True)
            shrink(shots / v / "windows.png", PRE / v / "fullscreenpreview.jpg", 1920, quality=88)
            shrink(shots / v / "windows.png", IMG / f"{v}.webp", 1600, quality=86)
            if (shots / v / "splash.png").exists():
                shrink(shots / v / "splash.png", PRE / v / "splash.png", 600, optimize=True)
        for src, dst, w in (("dark/launcher", "launcher", 1600), ("dark/popups", "popups", 1600), ("dark/editor", "editor", 1600), ("wide/launcher", "ultrawide", 1720), ("tall/desktop", "portrait", 600), ("dark/windows", "social", 1280)):
            shrink(shots / f"{src}.png", IMG / (dst + (".jpg" if dst == "social" else ".webp")), w, quality=86)
