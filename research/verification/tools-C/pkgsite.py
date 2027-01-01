# parse packages.ubuntu.com / packages.debian.org package pages: version + deps matching words
import sys,re,html,urllib.request
base,suite=sys.argv[1],sys.argv[2]
words=sys.argv[4].split(',')
for p in sys.argv[3].split(','):
    try:
        t=urllib.request.urlopen(urllib.request.Request(f'{base}/{suite}/{p}',headers={'User-Agent':'curl/8'}),timeout=60).read().decode('utf-8','replace')
    except Exception as e: print(suite,p,'ERR',e); continue
    m=re.search(r'<h1>\s*Package: [^(]*\(([^)]+)\)',t)
    ver=m.group(1).strip() if m else ('NOT FOUND' if 'No such package' in t or 'not available' in t.lower() else '?')
    deps=[]
    for kind,cls in (('dep','uldep'),('rec','ulrec'),('sug','ulsug')):
        for blk in re.findall(r'<ul class="%s">(.*?)</ul>'%cls,t,flags=re.S):
            for a in re.findall(r'<dt>(.*?)</dt>',blk,flags=re.S):
                names=re.findall(r'<a href="[^"]*">([^<]+)</a>',a)
                for n in names:
                    if any(w in n for w in words): deps.append(f'{kind}:{n}')
    print(suite,p,ver,sorted(set(deps)))
