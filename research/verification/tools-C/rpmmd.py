# usage: rpmmd.py FILE.zst|gz [FILE...] -- name1,name2 -- cap-substr1,cap2 -- filepath-substr
import sys,subprocess,re,xml.etree.ElementTree as ET
args=sys.argv[1:]
parts=[[]]
for a in args:
    if a=='--': parts.append([])
    else: parts[-1].append(a)
files=parts[0]; names=set(parts[1][0].split(',')) if len(parts)>1 and parts[1] else set()
caps=parts[2][0].split(',') if len(parts)>2 and parts[2] else []
fpat=parts[3][0].split(',') if len(parts)>3 and parts[3] else []
NS='{http://linux.duke.edu/metadata/common}'; R='{http://linux.duke.edu/metadata/rpm}'
for f in files:
    cmd=['zstd','-dc',f] if f.endswith('.zst') else ['gzip','-dc',f]
    p=subprocess.Popen(cmd,stdout=subprocess.PIPE)
    for ev,el in ET.iterparse(p.stdout):
        if el.tag!=NS+'package': continue
        n=el.findtext(NS+'name'); arch=el.findtext(NS+'arch')
        if arch in ('src','i686','i586'): el.clear(); continue
        v=el.find(NS+'version'); ver=v.get('ver')+'-'+v.get('rel')
        if n in names: print(f'{f}: PKG {n} {ver} ({arch})')
        fmt=el.find(NS+'format')
        if fmt is not None:
            for kind in ('requires','recommends','supplements'):
                e=fmt.find(R+kind)
                if e is None: continue
                for ent in e:
                    nm=ent.get('name')
                    for c in caps:
                        if c in nm: print(f'{f}: {n}-{ver} {kind.upper()} {nm}')
            for fe in fmt.findall(NS+'file'):
                for fp in fpat:
                    if fe.text and fe.text.endswith(fp): print(f'{f}: FILE {fe.text} in {n}-{ver}')
        el.clear()
    p.wait()
