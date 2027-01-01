# usage: layers.py IMAGE OUTDIR MAXMB  -> lists every layer's files, extracts config-like paths; verifies layer digest
import json,sys,subprocess,os,re,hashlib,tempfile
img,out,maxmb=sys.argv[1],sys.argv[2],int(sys.argv[3])
os.makedirs(out+'/x',exist_ok=True)
def raw(i): return json.loads(subprocess.run(['skopeo','inspect','--raw','docker://'+i],check=True,stdout=subprocess.PIPE).stdout)
m=raw(img)
if 'manifests' in m:
    d=[x for x in m['manifests'] if x['platform']['architecture']=='amd64'][0]['digest']
    img=img.rsplit(':',1)[0]+'@'+d; m=raw(img)
host,repo=re.match(r'([^/]+)/([^:@]+)',img).groups()
def tok():
    if host=='ghcr.io': u=f'https://ghcr.io/token?scope=repository:{repo}:pull'
    else: u=f'https://quay.io/v2/auth?service=quay.io&scope=repository:{repo}:pull'
    return json.loads(subprocess.run(['curl','-sSf',u],check=True,stdout=subprocess.PIPE).stdout)['token']
T=tok()
KEEP=re.compile(r'(^|/)(etc/(xdg|skel|kde|plasmalogin|sddm|profile\.d|environment\.d|dconf|default|kde[^/]*|gtk[^/]*|Trolltech.conf|passwd|shells|login.defs)|usr/etc|usr/lib/(plasmalogin|sddm|environment\.d|tmpfiles\.d|sysusers\.d|systemd/(user|system|user-preset|system-preset))|usr/share/(kde-settings|plasma/(look-and-feel|shells|layout-templates|desktoptheme)|color-schemes|plasmalogin|ublue-os|user-tmpfiles\.d|sddm|xdg-terminal-exec|factory)|usr/libexec/[^/]*(setup|hook)|usr/share/wallpapers/[^/]*(/metadata.json)?$|usr/share/backgrounds/[^/]*$)')
SKIP=re.compile(r'\.(png|jpg|jpeg|jxl|svgz?|webp|avif|so|gz|mo|flatpakref)$')
files=open(out+'/files.txt','a'); done=set(open(out+'/done.txt').read().split()) if os.path.exists(out+'/done.txt') else set()
import tarfile
for i,l in enumerate(m['layers']):
    c=(l.get('annotations') or {}); c=c.get('org.chunkah.component') or c.get('ostree.components') or ''
    dg=l['digest']
    if dg in done or dg=='sha256:4f4fb700ef54461cfa02571ae0db9a0dc1e0cdb5577484a6d75e68dc38e8acc1': continue
    if l['size']>maxmb*1048576 and 'unclaimed' not in c and 'unpackaged' not in c and 'kde-settings' not in c: print('skip',i,l['size']>>20,'MB',c[:100]); continue
    t=tempfile.NamedTemporaryFile(dir=out)
    for a in range(3):
        r=subprocess.run(['curl','-sSLf','--retry','3','-H','Authorization: Bearer '+T,'-o',t.name,f'https://{host}/v2/{repo}/blobs/{dg}'])
        if r.returncode==0: break
        T=tok()
    h=hashlib.sha256(open(t.name,'rb').read()).hexdigest()
    assert 'sha256:'+h==dg,(i,dg)
    p=subprocess.Popen(['zstd','-dc',t.name] if 'zstd' in l['mediaType'] else ['gzip','-dc',t.name],stdout=subprocess.PIPE)
    tf=tarfile.open(fileobj=p.stdout,mode='r|')
    for e in tf:
        n=e.name.lstrip('./')
        files.write(f"{oct(e.mode)[2:]}\t{e.uid}:{e.gid}\t{e.size}\t{i}\t{n}{' -> '+e.linkname if e.issym() or e.islnk() else ''}\n")
        # ostree layers: real content hard-linked to objects; handle separately
        if KEEP.search(n) and not SKIP.search(n) and '..' not in n:
            dst=os.path.join(out,'x',n)
            try:
                os.makedirs(os.path.dirname(dst),exist_ok=True)
                if e.issym():
                    if not os.path.lexists(dst): os.symlink(e.linkname,dst)
                elif e.isreg() and e.size<3000000: open(dst,'wb').write(tf.extractfile(e).read())
                elif e.islnk():
                    open(out+'/hardlinks.txt','a').write(n+'\t'+e.linkname+'\n')
            except OSError as ex: print('err',n,ex)
        
    p.wait(); files.flush(); open(out+'/done.txt','a').write(dg+'\n')
print('finished',img)
