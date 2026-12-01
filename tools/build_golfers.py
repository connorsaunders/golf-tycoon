# Run from the tools/ folder: python3 build_golfers.py
import re,json
src=open('data/course-layout.lua').read();H=json.loads(re.search(r'local HOLES = (\{.*\})$',src,re.M)[1].replace('{','[').replace('}',']'))
hs=[]
for n,p,y,l,gx,gz in H:
    q=list(zip(l[::2],l[1::2]))[:-1]+[(gx,gz)]
    hs.append('\t{'+', '.join('{%d, %d}'%a for a in q)+'},')
o=open('templates/golf_head.lua').read()
r=open('templates/routes.lua').read().replace('@HOLES@','\n'.join(hs))
for k,v in(('@ROUTES@',r),('@SERVER@',open('templates/server.lua').read()),('@CLIENT@',open('templates/client.lua').read())): assert ']==]' not in v; o=o.replace(k,v.rstrip())
open('../build/06-golfers.lua','w').write(o)
for nm,t in(('routes',r),('server',open('templates/server.lua').read()),('client',open('templates/client.lua').read()),('all',o)):
    s=re.sub(r'--[^\n]*','',t);s=re.sub(r'"[^"\n]*"','""',s);k=lambda w:len(re.findall(r'\b%s\b'%w,s))
    print(nm,len(t),'open',k('function')+k('if')+k('for')+k('while')-0,'bare do',len(re.findall(r'\bwhile\b|\bfor\b',s))-k('do'),'end',k('end'),[(s.count(a),s.count(b)) for a,b in('()','{}','[]')])
