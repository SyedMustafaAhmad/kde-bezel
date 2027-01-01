import json,sys,urllib.request
img,tag,tokf=sys.argv[1:4]
tok=open(tokf).read().strip()
def get(path,acc):
    r=urllib.request.Request(f'https://ghcr.io/v2/{img}/{path}',headers={'Authorization':'Bearer '+tok,'Accept':acc})
    return urllib.request.urlopen(r,timeout=120).read()
ACC='application/vnd.oci.image.index.v1+json,application/vnd.oci.image.manifest.v1+json,application/vnd.docker.distribution.manifest.v2+json,application/vnd.docker.distribution.manifest.list.v2+json'
m=json.loads(get('manifests/'+tag,ACC))
if 'manifests' in m:
    dg=[x for x in m['manifests'] if x.get('platform',{}).get('architecture')=='amd64'][0]['digest']
    m=json.loads(get('manifests/'+dg,ACC))
print('layers',len(m['layers']),'annotations',list((m.get('annotations') or {}).keys())[:20])
cfg=json.loads(get('blobs/'+m['config']['digest'],'*/*'))
open(f'cfg-{img.split("/")[-1]}-{tag}.json','w').write(json.dumps(cfg))
json.dump(m,open(f'man-{img.split("/")[-1]}-{tag}.json','w'))
lab=cfg.get('config',{}).get('Labels') or {}
print('created',cfg.get('created'))
for k,v in lab.items(): print(' ',k,'=',v[:300].replace('\n',' '))
