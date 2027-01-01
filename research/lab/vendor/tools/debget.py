import re,sys,subprocess,hashlib,os
base,pk=sys.argv[1],sys.argv[2]
d={}
for b in open(pk).read().split('\n\n'):
    f=dict(re.findall(r'^([A-Za-z0-9-]+): (.*)$',b,re.M))
    if f: d[f['Package']]=f
for n in sys.argv[3:]:
    f=d[n]; os.makedirs(n+'/x',exist_ok=True)
    b=subprocess.run(['curl','-sSfL',base+f['Filename']],check=True,stdout=subprocess.PIPE).stdout
    assert hashlib.sha256(b).hexdigest()==f['SHA256']
    open(n+'/p.deb','wb').write(b); subprocess.run(['dpkg-deb','-x',n+'/p.deb',n+'/x'],check=True); subprocess.run(['dpkg-deb','-e',n+'/p.deb',n+'/ctl'],check=True)
    print(n,f['Version'],'sha256 ok')
