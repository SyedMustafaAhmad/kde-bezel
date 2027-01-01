#!/usr/bin/env python3
"""Standalone reproduction of WallpaperPackage::findPreferredImageInPackage
(plasma-workspace/wallpapers/image/plugin/finder/packagefinder.cpp, Plasma 6.8).

usage: pick_repro.py TARGET_WxH CANDIDATE_FILE_NAME...
Candidates whose base name is not WIDTHxHEIGHT are ignored, as in the original.
"""
import sys

def res_size(base):
    i = base.find("x")
    if i == -1:
        return None
    try:
        w, h = int(base[:i]), int(base[i + 1:])
    except ValueError:
        return None          # QString::toInt() would yield 0 -> empty size -> skipped
    return (w, h) if w > 0 and h > 0 else None

def distance(size, desired):
    desired_ar = desired[0] / desired[1] if desired[1] > 0 else 0
    cand_ar = size[0] / size[1] if size[1] > 0 else float("inf")
    delta = size[0] - desired[0]
    delta = delta if delta >= 0 else -delta * 2      # penalise scaling up
    return abs(cand_ar - desired_ar) * 25000 + delta

def pick(target, names):
    best, preferred = float("inf"), None
    for name in names:
        size = res_size(name.split(".")[0])           # QFileInfo::baseName(): up to the first dot
        if size is None:
            continue
        d = distance(size, target)
        if preferred is None or d < best:
            preferred, best = name, d
    return preferred, best

if __name__ == "__main__":
    tw, th = (int(v) for v in sys.argv[1].split("x"))
    name, d = pick((tw, th), sys.argv[2:])
    print(f"{tw}x{th} -> {name} (distance {d:.1f})")
