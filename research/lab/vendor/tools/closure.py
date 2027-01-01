import re,sys,os,subprocess,tarfile,io
kind=sys.argv[1]
want=['curl','wget','wget2','libnotify','libnotify-bin','kdialog','inotify-tools','python','python3','jq','coreutils','systemd','dbus-user-session','frameworkintegration','kpackage','plasma-login-manager','sddm','plasma-setup','qt6-tools','capitaine-cursors','cachyos-kde-settings','desktop-base','glib2','libglib2.0-bin']
pk={};prov={}
def add(n,deps,provs):
    if n in pk: return
    pk[n]=deps
    for p in provs: prov.setdefault(p,[]).append(n)
strip=lambda d: re.split(r'[<>=: (]',d.strip())[0]
if kind=='arch':
    for db in sys.argv[3].split(','):
        t=tarfile.open(db)
        for m in t:
            if m.name.endswith('/desc'):
                s=t.extractfile(m).read().decode(); g=lambda k:(re.search('%'+k+'%\n((?:.+\n)+)',s) or [None,''])[1].split('\n')[:-1]
                add(g('NAME')[0],[[strip(x)] for x in g('DEPENDS')],[strip(x) for x in g('PROVIDES')])
else:
    rec=True
    for b in open(sys.argv[3]).read().split('\n\n'):
        f=dict(re.findall(r'^([A-Za-z-]+): (.*)$',b,re.M))
        if not f: continue
        d=', '.join(f.get(k,'') for k in (['Pre-Depends','Depends','Recommends']))
        add(f['Package'],[[strip(a) for a in x.split('|')] for x in d.split(',') if x.strip()],[strip(x) for x in f.get('Provides','').split(',') if x.strip()])
        if kind=='deb' and f.get('Priority') in ('required','important','standard'): sys.argv[2]+=','+f['Package']
seen={};q=[(r,'(root)') for r in sys.argv[2].split(',')]
while q:
    n,why=q.pop(0)
    if n not in pk:
        c=prov.get(n)
        if not c: continue
        if any(x in seen for x in c): continue
        n=c[0]
    if n in seen: continue
    seen[n]=why
    for alt in pk[n]:
        if any(a in seen or any(x in seen for x in prov.get(a,[])) for a in alt): continue
        for a in alt:
            if a in pk or a in prov: q.append((a,n)); break
print(kind,sys.argv[2][:80],len(seen),'packages')
for w in want: 
    if w in pk: print('  ',w,'YES via '+seen[w] if w in seen else 'no')
