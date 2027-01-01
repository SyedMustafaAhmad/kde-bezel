import json,sys,urllib.request,subprocess,re,os
img,tag,tokf=sys.argv[1:4]
tok=open(tokf).read().strip()
name=img.split('/')[-1]
m=json.load(open(f'man-{name}-{tag}.json'))
comp={}
for l in m['layers']:
    a=l.get('annotations') or {}
    for c in (a.get('org.chunkah.component') or a.get('ostree.components') or '').replace(',',' ').split():
        comp[c]=l
rp=sorted(c[4:] for c in comp if c.startswith('rpm/'))
print(name,tag,'rpm components:',len(rp))
for w in ('plasma-workspace','plasma-desktop','plasma-login-manager','kcm-plasmalogin','sddm','sddm-kcm','sddm-breeze','kf6-frameworkintegration','qt6-qttools','konsole','ptyxis','systemd','glib2','kf6-kpackage','kf6-knewstuff','plasma-discover','steamdeck-kde-presets','steamdeck-kde-presets-desktop','kvantum','qt6ct','kde-settings-plasmalogin','aurorae','plymouth','plasma-welcome'):
    print('  ',w,'PRESENT' if w in rp else 'absent')
print('  other matches:',[x for x in rp if re.search(r'sddm|login-manager|plasmalogin|qdbus|kde-presets|branding|bazzite-|aurora',x)][:40])
for pk in sys.argv[4:]:
    l=comp.get('rpm/'+pk)
    if not l: print('no layer for',pk); continue
    fn=f'layer-{name}-{pk}.tar'
    if not os.path.exists(fn):
        r=urllib.request.Request(f'https://ghcr.io/v2/{img}/blobs/{l["digest"]}',headers={'Authorization':'Bearer '+tok})
        open(fn,'wb').write(urllib.request.urlopen(r,timeout=300).read())
    mt=l.get('mediaType','')
    cmd=['tar','-tf',fn] + (['--zstd'] if 'zstd' in mt else ['-z'] if 'gzip' in mt else [])
    out=subprocess.run(cmd,capture_output=True,text=True).stdout.splitlines()
    vs=sorted(set(x for x in out if re.search(r'\.so\.\d+\.\d+\.\d+$',x) or re.search(r'/bin/qdbus|bin/busctl|bin/gdbus',x)))
    print(' layer',pk,l['size'],'files',len(out)); [print('    ',x) for x in vs[:12]]
