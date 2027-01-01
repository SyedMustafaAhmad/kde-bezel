#!/usr/bin/env python3
"""mkfix.py OUTDIR - crude TEST fixtures (never product artwork) for the visual rig. Run inside the rig.
Writes OUTDIR/pair/.local/share/...: two Global Themes org.example.vistest.{dark,light} with their own preview images, two
colour schemes, two Plasma Styles vistest-{dark,light} (12 px corners, 2 px outline in a colour-scheme class, wallpaper
declared in plasmarc), the wallpaper package VisTestWall with images/ and images_dark/.
Style variants for single-file experiments are made by stylegen.py."""
import json, os, re, sys
from PIL import Image, ImageDraw, ImageFont
import stylegen
out = sys.argv[1]; share = f"{out}/pair/.local/share"
def w(p, s):
    os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "w").write(s)
def font(n): return ImageFont.truetype("/usr/share/fonts/noto/NotoSans-Regular.ttf", n)
def picture(path, size, bg, fg, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im = Image.new("RGB", size, bg); d = ImageDraw.Draw(im); W, H = size; n = max(14, H // 22)
    for i in range(0, 6): d.rectangle([i*W//40, i*H//40, W-1-i*W//40, H-1-i*H//40], outline=fg, width=max(1, H//400))
    d.text((W//2, H//3), text, fill=fg, font=font(n), anchor="mm", align="center"); im.save(path)
for v, base, accent, bg, fg in (("dark", "BreezeDark", "255,0,200", (40, 0, 60), (255, 120, 255)), ("light", "BreezeLight", "0,150,60", (255, 250, 180), (0, 90, 30))):
    V = v.capitalize(); id_ = f"org.example.vistest.{v}"; lnf = f"{share}/plasma/look-and-feel/{id_}"
    w(f"{lnf}/metadata.json", json.dumps({"KPackageStructure": "Plasma/LookAndFeel", "KPlugin": {"Id": id_, "Name": f"VisTest {V}", "Description": "Test material, not a theme", "Version": "0.1", "License": "CC0-1.0", "Authors": [{"Name": "test"}]}}, indent=1))
    w(f"{lnf}/contents/defaults", f"[kdeglobals][KDE]\nwidgetStyle=Breeze\n\n[kdeglobals][General]\nColorScheme=VisTest{V}\n\n[kdeglobals][Icons]\nTheme={'breeze-dark' if v=='dark' else 'breeze'}\n\n[plasmarc][Theme]\nname=vistest-{v}\n")
    picture(f"{lnf}/contents/previews/preview.png", (600, 337), bg, fg, f"VISTEST {V.upper()}\nown preview.png")
    picture(f"{lnf}/contents/previews/fullscreenpreview.jpg", (1920, 1080), bg, fg, f"VISTEST {V.upper()}\nfullscreenpreview")
    c = open(f"/usr/share/color-schemes/{base}.colors").read()
    c = re.sub(r"(?m)^(DecorationFocus|DecorationHover)=.*", rf"\1={accent}", c)
    c = re.sub(r"(?m)^(Name(\[[^]]*\])?|ColorScheme)=.*\n", "", c); c = c.replace("[General]\n", f"[General]\nColorScheme=VisTest{V}\nName=VisTest {V}\n")
    w(f"{share}/color-schemes/VisTest{V}.colors", c)
    stylegen.style(f"{share}/plasma/desktoptheme/vistest-{v}", f"vistest-{v}", stylegen.FOUR, wallpaper="VisTestWall")
    for s in ((2880, 1920), (2560, 1600), (1920, 1080), (3440, 1440)):
        picture(f"{share}/wallpapers/VisTestWall/contents/images{'_dark' if v=='dark' else ''}/{s[0]}x{s[1]}.png", s, bg, fg, f"VisTestWall {V.upper()} {s[0]}x{s[1]}")
w(f"{share}/wallpapers/VisTestWall/metadata.json", json.dumps({"KPackageStructure": "Wallpaper/Images", "KPlugin": {"Id": "VisTestWall", "Name": "VisTestWall", "License": "CC0-1.0"}}))
