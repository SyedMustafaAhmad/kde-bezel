import json,sys,urllib.request,urllib.parse,re
q=sys.argv[1]; n=int(sys.argv[2]) if len(sys.argv)>2 else 8
u='https://community.frame.work/search.json?q='+urllib.parse.quote(q)
try:
    d=json.loads(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'curl/8'}),timeout=40).read())
except Exception as e:
    print('ERR',e); sys.exit()
tp={t['id']:t for t in d.get('topics',[])}
for p in d.get('posts',[])[:n]:
    t=tp.get(p['topic_id'],{})
    print(f"- t/{p['topic_id']}/{p['post_number']} {p['username']} {p['created_at'][:10]} [{t.get('title','')[:60]}]: {re.sub(r'\s+',' ',p.get('blurb',''))[:330]}")
