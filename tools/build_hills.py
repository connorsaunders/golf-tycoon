# Run from the tools/ folder: python3 build_hills.py
import json,re,math
from PIL import Image,ImageDraw
e=json.load(open('data/elevation.json')); GX,GZ=53,61
at=lambda i,j:e[j*GX+i]
# datum: mean elevation near the spawn pad (x -60..88, z -54..24)
pad=[at(i,j) for i in range(GX) for j in range(GZ) if -60<=-560+i*24<=88 and -54<=-430+j*24<=24]
datum=sum(pad)/len(pad); lo=min(e); base=round((lo-datum)*2,1)
def b36(v):
    d='0123456789abcdefghijklmnopqrstuvwxyz'; assert 0<=v<1296; return d[v//36]+d[v%36]
rows=[''.join(b36(round((at(i,j)-lo)*20)) for i in range(GX)) for j in range(GZ)]
L='local ELEV_BASE = %s\nlocal ELEV = {\n%s\n}\n'%(base,',\n'.join('"%s"'%r for r in rows))
head='''-- Hilly run-down 9-hole course. Paste into the Studio Command Bar while the game is stopped. SAVE FIRST.
-- Layout: (c) OpenStreetMap contributors, ODbL (openstreetmap.org/copyright). Elevation: USGS 3DEP/NED.
'''
data=open('data/course-layout.lua').read()
out=head+data+'\n'+L+open('templates/hills_body.lua').read(); open('../build/03-course-hills.lua','w').write(out)
s=re.sub(r'--[^\n]*','',out); s=re.sub(r'"[^"\n]*"','""',s); k=lambda w:len(re.findall(r'\b%s\b'%w,s))
print('bytes',len(out),'open',k('function')+k('if')+k('for')+k('while'),'end',k('end'),[(s.count(a),s.count(b)) for a,b in('()','{}','[]')],'datum',datum,'base',base)
# mirror of the Luau pipeline
def S(i,j): return int(rows[max(0,min(GZ-1,j))][max(0,min(GX-1,i))*2:][:2],36)/10+base
def cu(a,b,c,d,t): return b+.5*t*(c-a+t*(2*a-5*b+4*c-d+t*(3*(b-c)+d-a)))
def el(x,z):
    fx,fz=(x+560)/24,(z+430)/24;i,j=math.floor(fx),math.floor(fz)
    r=[cu(*[S(i+m,j+n) for m in(-1,0,1,2)],fx-i) for n in(-1,0,1,2)]; return cu(*r,fz-j)
X0,Z0,NX,NZ=-560,-432,310,361
H=[[el(X0+i*4+2,Z0+j*4+2) for j in range(NZ)] for i in range(NX)]; P=[['Grass']*NZ for _ in range(NX)]
D={}
for m in re.finditer(r'local (\w+) = (\{.*\})$',data,re.M): D[m[1]]=json.loads(m[2].replace('{','[').replace('}',']'))
def cin(rings):
    zs=[z for r in rings for z in r[1::2]];o=[]
    for j in range(max(0,int((min(zs)-Z0)//4)-1),min(NZ,int((max(zs)-Z0)//4)+2)):
        m=Z0+j*4+2;h=[]
        for r in rings:
            p=list(zip(r[::2],r[1::2]))
            for (a,b),(x,y) in zip(p,p[1:]+p[:1]):
                if (b>m)!=(y>m): h.append(a+(m-b)*(x-a)/(y-b))
        h.sort()
        for a,b in zip(h[::2],h[1::2]): o+=[(i-1,j) for i in range(max(1,math.ceil((a-X0+2)/4)),min(NX,math.floor((b-X0+2)/4))+1)]
    return o
def near(p,w):
    o=set();r=w/2;q=list(zip(p[::2],p[1::2]))
    for (a,b),(c,d) in zip(q,q[1:]):
        l=max((c-a)**2+(d-b)**2,.01)
        for i in range(max(0,int((min(a,c)-r-X0)//4)-1),min(NX,int((max(a,c)+r-X0)//4)+2)):
            for j in range(max(0,int((min(b,d)-r-Z0)//4)-1),min(NZ,int((max(b,d)+r-Z0)//4)+2)):
                x,z=X0+i*4+2,Z0+j*4+2;t=max(0,min(1,((x-a)*(c-a)+(z-b)*(d-b))/l))
                if math.hypot(x-a-t*(c-a),z-b-t*(d-b))<=r:o.add((i,j))
    return o
def paint(c,m):
    for i,j in c:P[i][j]=m
def lev(c,k):
    if c:
        m=sum(H[i][j] for i,j in c)/len(c)
        for i,j in c:H[i][j]=m+(H[i][j]-m)*k
def each(n,m,k=None):
    for f in D[n]:
        c=cin(f);assert c,(n,'empty');paint(c,m)
        if k is not None:lev(c,k)
def blur():
    global H
    H=[[(lambda v:sum(v)/len(v))([H[a][b] for a in range(max(0,i-1),min(NX,i+2)) for b in range(max(0,j-1),min(NZ,j+2))]) for j in range(NZ)] for i in range(NX)]
for i in range(NX):
    for j in range(NZ):
        x,z=X0+i*4+2,Z0+j*4+2;t=min(1,math.hypot(max(-60-x,x-88,0),max(-54-z,z-24,0))/50);t=t*t*(3-2*t);H[i][j]=-1+(H[i][j]+1)*t
each('RANGE','L');each('FAIRWAYS','L');each('MINI','Gr',0);each('PARKING','A',.3);each('SHELTER','Gr',.1)
for w,l in D['ROADS']:paint(near(l,w+2),'A')
for p in D['PATHS']:paint(near(p,8),'C')
each('TEES','S',0);each('GREENS','S',.25)
blur();blur()
for f in D['BUNKERS']:
    c=cin(f);paint(c,'Sa')
    for i,j in c:H[i][j]-=3
for f in D['POND']:
    c=cin(f);paint(c,'M');lev(c,0)
    for i,j in c:H[i][j]-=5
for l in D['STREAM']:
    paint(near(l,12),'M')
    for i,j in near(l,10):H[i][j]-=5
blur()
print('y range',min(map(min,H)),max(map(max,H)))
ang=lambda i,j:math.degrees(math.atan(math.hypot(H[min(i+1,NX-1)][j]-H[i-1][j],H[i][min(j+1,NZ-1)]-H[i][j-1])/8))
al=sorted(ang(i,j) for i in range(1,NX-1) for j in range(1,NZ-1));print('slope median',al[len(al)//2],'99%',al[int(len(al)*.99)],'max',al[-1])
for n,p,y,l,gx,gz in D['HOLES']:
    h=lambda x,z:H[int((x-X0)//4)][int((z-Z0)//4)]
    c=[(i,j) for i,j in cin(min(D['GREENS'],key=lambda f:math.dist((sum(f[0][::2])/len(f[0][::2]),sum(f[0][1::2])/len(f[0][1::2])),(gx,gz)))) ]
    print('hole',n,'tee y',round(h(l[0],l[1])),'green y',round(h(gx,gz)),'cup slope',round(ang(int((gx-X0)//4),int((gz-Z0)//4)),1),'green cells',len(c))
for k in D['BRIDGES']: print('bridge ends',round(h(k[0],k[1]),1),round(h(k[-2],k[-1]),1))
pads=[H[int((x-X0)//4)][int((z-Z0)//4)] for x in range(-46,79,4) for z in range(-42,17,4)];print('pad',min(pads),max(pads))
print('voxels approx',sum(1 for _ in range(1)),'')
C={'Grass':(110,102,60),'L':(140,130,70),'Gr':(98,90,62),'A':(72,72,70),'C':(150,140,122),'S':(112,140,60),'Sa':(215,195,150),'M':(84,90,100)}
im=Image.new('RGB',(NX,NZ))
for i in range(NX):
    for j in range(NZ):
        sx=(H[min(i+1,NX-1)][j]-H[max(i-1,0)][j])/8;sz=(H[i][min(j+1,NZ-1)]-H[i][max(j-1,0)])/8
        s=max(.35,min(1.6,1+(sx+sz)*1.6));im.putpixel((i,j),tuple(min(255,int(c*s)) for c in C[P[i][j]]))
im=im.resize((NX*3,NZ*3),Image.BICUBIC);d=ImageDraw.Draw(im);W=lambda x,z:((x-X0)/4*3,(z-Z0)/4*3)
for n,p,y,l,gx,gz in D['HOLES']:
    x,z=W(l[0],l[1]);d.ellipse([x-9,z-9,x+9,z+9],fill='white');d.text((x-3,z-6),str(n),fill='black')
x,z=W(0,0);d.rectangle([x-4,z-4,x+4,z+4],outline='red',width=2);im.save('../docs/hills.png')
