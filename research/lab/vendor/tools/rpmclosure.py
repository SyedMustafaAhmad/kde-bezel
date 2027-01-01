import sys,re,xml.etree.ElementTree as ET
xmls,roots,rec=sys.argv[1].split(','),sys.argv[2].split(','),sys.argv[3]=='rec'
C='{http://linux.duke.edu/metadata/common}';R='{http://linux.duke.edu/metadata/rpm}'
P={};prov={}
for x in xmls:
    for ev,e in ET.iterparse(x):
        if e.tag!=C+'package': continue
        if e.find(C+'arch').text in('x86_64','noarch'):
            n=e.find(C+'name').text; f=e.find(C+'format')
            g=lambda k:[y.get('name') for y in (f.find(R+k) if f.find(R+k) is not None else [])]
            P[n]=(g('requires'),g('recommends') if rec else []); 
            for p in g('provides')+[y.text for y in f.findall(C+'file')]: prov.setdefault(p,set()).add(n)
        e.clear()
seen={};q=[(r,'(root)') for r in roots]
while q:
    n,w=q.pop(0)
    if n.startswith('('):  # rich dep: take first name of "a if b"/"a or b" when condition seen; approximate
        m=re.match(r'\(+([^ ()]+)',n); n=m[1]
        if ' if ' in n: continue
    c=[n] if n in P else sorted(prov.get(n,[]),key=len)
    if not c or any(x in seen for x in c): continue
    n=c[0]; seen[n]=w; a,b=P[n]
    for d in a+b: q.append((d,n))
print(len(seen),'packages')
for w in ['curl','wget','wget2','wget2-wget','libnotify','libnotify-tools','kdialog','inotify-tools','python3','python313','python314','jq','coreutils','systemd','qt6-tools-qdbus','sddm-qt6','sddm','plasma6-login-manager','plasma6-branding-openSUSE','plasma6-theme-openSUSE','sddm-qt6-branding-openSUSE','plasma-setup','kde-settings-plasma','kde-settings-plasmalogin','plasma-lookandfeel-fedora','desktop-backgrounds-kde']:
    if w in P: print('  ',w,'YES via '+seen[w] if w in seen else 'no')
