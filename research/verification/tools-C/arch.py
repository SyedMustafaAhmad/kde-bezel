import json,urllib.request,sys
def j(u):
    try: return json.loads(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'curl/8'}),timeout=40).read())
    except Exception as e: return {'err':str(e)}
for p in sys.argv[1].split(','):
    d=j(f'https://archlinux.org/packages/extra/x86_64/{p}/json/')
    if 'err' in d:
        d=j(f'https://archlinux.org/packages/core/x86_64/{p}/json/')
    if 'err' in d: print(p,'ERR',d['err']); continue
    print(p,d['pkgver']+'-'+d['pkgrel'],'repo',d['repo'],'groups',d['groups'],'updated',d['last_update'][:10])
    if p in ('plasma-workspace','plasma-integration','plasma-desktop','plasma-meta','knewstuff','kpackage','qt6-tools'):
        print('    depends:',[x for x in d['depends'] if any(w in x for w in ('frameworkintegration','qt6-tools','sddm','login','knewstuff','kpackage'))],'opt:',[x for x in d['optdepends'] if any(w in x for w in ('frameworkintegration','qt6-tools','sddm','login'))])
    if p=='plasma-meta': print('    all depends:',d['depends'])
for p in sys.argv[2].split(','):
    d=j(f'https://archlinux.org/packages/extra/x86_64/{p}/files/json/')
    if 'err' in d: d=j(f'https://archlinux.org/packages/core/x86_64/{p}/files/json/')
    print(p,'bin files:',[f for f in d.get('files',[]) if f.startswith('usr/bin/') and any(w in f for w in ('qdbus','busctl','gdbus'))])
