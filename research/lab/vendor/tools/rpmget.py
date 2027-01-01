#!/usr/bin/env python3
# usage: rpmget.py find|get REPOBASE OUTDIR regex...   (verifies sha256 chain repomd -> primary -> package)
import sys,re,os,hashlib,subprocess,urllib.request,xml.etree.ElementTree as ET
mode,base,out=sys.argv[1:4]; pats=[re.compile(p) for p in sys.argv[4:]]
base=base.rstrip('/')+'/'
os.makedirs(out,exist_ok=True)
def g(u): return subprocess.run(['curl','-sSLf','--retry','3',u],check=True,stdout=subprocess.PIPE).stdout
import urllib.parse
key=hashlib.sha256(base.encode()).hexdigest()[:12]
cache=os.path.join(out,'..','_meta'); os.makedirs(cache,exist_ok=True)
pf=os.path.join(cache,key+'.xml')
if not os.path.exists(pf):
    md=ET.fromstring(g(base+'repodata/repomd.xml'))
    ns={'r':'http://linux.duke.edu/metadata/repo'}
    d=[x for x in md.findall('r:data',ns) if x.get('type')=='primary'][0]
    b=g(base+d.find('r:location',ns).get('href'))
    c=d.find('r:checksum',ns)
    assert hashlib.new(c.get('type'),b).hexdigest()==c.text,'primary checksum'
    x=subprocess.run(['zstd','-dc'] if d.find('r:location',ns).get('href').endswith('zst') else ['gzip','-dc'],input=b,stdout=subprocess.PIPE,check=True).stdout
    open(pf,'wb').write(x)
C='{http://linux.duke.edu/metadata/common}'
best={}
for ev,e in ET.iterparse(pf):
    if e.tag==C+'package':
        n=e.find(C+'name').text
        if any(p.fullmatch(n) for p in pats) and e.find(C+'arch').text in('x86_64','noarch'):
            v=e.find(C+'version'); k=(n,)
            best.setdefault(n,[]).append((int(e.find(C+'time').get('build')),v.get('ver')+'-'+v.get('rel'),e.find(C+'location').get('href'),e.find(C+'checksum').get('type'),e.find(C+'checksum').text,e.find(C+'summary').text))
        e.clear()
for n in sorted(best):
    t,v,h,ct,cs,s=max(best[n])
    print(n,v,'|',s)
    if mode=='get':
        d=os.path.join(out,n); 
        if os.path.exists(d): continue
        os.makedirs(d); b=g(base+h)
        assert hashlib.new(ct,b).hexdigest()==cs,'pkg checksum'
        f=os.path.join(d,'p.rpm'); open(f,'wb').write(b)
        os.makedirs(d+'/x'); subprocess.run(['bsdtar','-xf',f,'-C',d+'/x','--no-same-owner','--no-same-permissions'],check=True)
        print('   sha256 ok, extracted',d)
