#!/usr/bin/env python3
"""difftree.py A B - compare two configuration trees key by key (INI files) or byte by byte (everything else)."""
import sys, os, re
a, b = sys.argv[1:3]
def files(r): return {os.path.relpath(os.path.join(d, f), r) for d, _, fs in os.walk(r) for f in fs}
def ini(p):
    try: t = open(p, encoding="utf-8").read()
    except Exception: return None
    if not re.search(r"^\[", t, re.M) or t.lstrip().startswith("{"): return None
    out, g = {}, ""
    for l in t.splitlines():
        if l.startswith("["): g = l
        elif "=" in l: k, v = l.split("=", 1); out[(g, k)] = v
        elif l.strip(): out[(g, l)] = ""
    return out
fa, fb = files(a), files(b); n = 0
for f in sorted(fa | fb):
    if f not in fa: print("ONLY AFTER ", f); n += 1; continue
    if f not in fb: print("ONLY BEFORE", f); n += 1; continue
    pa, pb = os.path.join(a, f), os.path.join(b, f)
    if open(pa, "rb").read() == open(pb, "rb").read(): continue
    ia, ib = ini(pa), ini(pb)
    if ia is None or ib is None: print("DIFFERS    ", f); n += 1; continue
    ks = [k for k in sorted(set(ia) | set(ib)) if ia.get(k) != ib.get(k)]
    if not ks: print("order only ", f)
    for k in ks: print(f"KEY {f} {k[0]} {k[1]}: {str(ia.get(k))[:70]} -> {str(ib.get(k))[:70]}"); n += 1
print("differences:", n)
