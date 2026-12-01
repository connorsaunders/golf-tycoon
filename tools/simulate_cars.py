# Run from the tools/ folder: python3 simulate_cars.py
import math,re
U=(107/110.1,-26/110.1);VV=(-U[1],U[0])
P=lambda u,v:(70+u*U[0]+v*VV[0],35+u*U[1]+v*VV[1])
def off(L,d):
    o=[]
    for i,p in enumerate(L):
        a,b=L[max(0,i-1)],L[min(len(L)-1,i+1)];q=math.dist(a,b);o.append((p[0]-(b[1]-a[1])/q*d,p[1]+(b[0]-a[0])/q*d))
    return o
drive=[(-403,-59),(-329,-43),(-270,-27),(-242,-14),(-204,10),(-140,27),(-78,51),(-52,46),(43,15),(64,16),(82,22),(93,32)]
arr=off([(-548,-10),(-450,-61)],5)+off(drive,2.6)+[P(21.5,14)]
dep=[P(27,21),P(26,8)]+off(drive[::-1],2.6)+off([(-463,-82),(-548,-38)],2)
stalls=[(49.25,0),(64.25,1),(79.25,0),(94.25,0),(49.25,1),(64.25,0),(79.25,1)]
def chaikin(L,n=3):
    for _ in range(n):
        o=[L[0]]
        for a,b in zip(L,L[1:]): o+=[(a[0]*.75+b[0]*.25,a[1]*.75+b[1]*.25),(a[0]*.25+b[0]*.75,a[1]*.25+b[1]*.75)]
        L=o+[L[-1]]
    return L
def resample(L,s=4):
    o=[L[0]];acc=0
    for a,b in zip(L,L[1:]):
        d=math.dist(a,b)
        if d==0: continue
        t=s-acc
        while t<=d: o.append((a[0]+(b[0]-a[0])*t/d,a[1]+(b[1]-a[1])*t/d));t+=s
        acc=(acc+d)%s
    if math.dist(o[-1],L[-1])>.2:o.append(L[-1])
    return o
def routes(u,row):
    end=8.5 if row==0 else 41.5;mid=20 if row==0 else 30
    A=resample(chaikin(arr+[P(22,26),P(u-14,28),P(u,28 if row==0 else 27),P(u,mid),P(u,end)]))
    R=resample(chaikin([P(u,end),P(u,mid-1 if row==0 else 31),P(u,22),P(u+6,22),P(u+9,22)]))
    X=resample(chaikin([P(u+9,22),P(u,22),P(40,22)]+dep))
    return A,R,X
def ln(L):return sum(math.dist(a,b) for a,b in zip(L,L[1:]))
def samp(L,d):
    if d<=0:
        a,b=L[0],L[1];q=math.dist(a,b);return (a[0]+(b[0]-a[0])*d/q,a[1]+(b[1]-a[1])*d/q)
    for a,b in zip(L,L[1:]):
        q=math.dist(a,b)
        if d<=q:return (a[0]+(b[0]-a[0])*d/q,a[1]+(b[1]-a[1])*d/q)
        d-=q
    a,b=L[-2],L[-1];q=math.dist(a,b);return (b[0]+(b[0]-a[0])*d/q,b[1]+(b[1]-a[1])*d/q)
N,SP,PARK,REV=len(stalls),24,50,7;CY=N*SP
RT=[routes(*s) for s in stalls]
print('lengths',[[round(ln(x)) for x in r] for r in RT][:2])
def state(k,t):
    ph=(t-k*SP)%CY;A,R,X=RT[k];ta=ln(A)/26;tx=ln(X)/26
    if ph<ta:L,d,f=A,ln(A)*(1-(1-ph/ta)**1.4),1
    elif ph<ta+PARK:L,d,f=A,ln(A),1
    elif ph<ta+PARK+REV:
        q=(ph-ta-PARK)/REV;L,d,f=R,ln(R)*q*q*(3-2*q),-1
    elif ph<ta+PARK+REV+tx:L,d,f=X,ln(X)*((ph-ta-PARK-REV)/tx)**1.4,1
    else:return None
    a,b=samp(L,d+3.5),samp(L,d-3.5);return ((a[0]+b[0])/2,(a[1]+b[1])/2),math.atan2((a[1]-b[1])*f,(a[0]-b[0])*f)
print('max need',max(ln(a)/26+PARK+REV+ln(x)/26 for a,r,x in RT),'cycle',CY)
def box(s):
    (x,z),a=s;c,n=math.cos(a),math.sin(a);return [(x+i*c-j*n,z+i*n+j*c) for i in(-5.5,0,5.5) for j in(-2.2,0,2.2)]
def hit(s,t):
    if math.dist(s[0],t[0])>12.5:return False
    (x,z),a=t;c,n=math.cos(a),math.sin(a)
    return any(abs((p-x)*c+(q-z)*n)<5.5 and abs(-(p-x)*n+(q-z)*c)<2.2 for p,q in box(s))
bad={};jump=0;turn=0;prev={}
statics=[((P(u,v)),math.atan2(*(lambda w:(w[1],w[0]))((VV[0]*(1 if v>20 else -1),VV[1]*(1 if v>20 else -1))))) for u,v in [(56.75,8.5),(86.75,8.5),(26.75,41.5),(41.75,41.5),(86.75,41.5),(101.75,41.5)]]
for i in range(int(CY*10)):
    t=i/10;S=[state(k,t) for k in range(N)]
    for a in range(N):
        if not S[a]:prev.pop(a,None);continue
        if a in prev:
            jump=max(jump,math.dist(prev[a][0],S[a][0]));da=abs((S[a][1]-prev[a][1]+math.pi)%(2*math.pi)-math.pi)
            if da>turn:turn=da;tw=(a,round(t,1),round((t-a*SP)%CY,1))
        prev[a]=S[a]
        for b in range(a):
            if S[b] and (hit(S[a],S[b]) or hit(S[b],S[a])):bad.setdefault((b,a),[]).append(t)
        for j,s in enumerate(statics):
            if hit(S[a],s) or hit(s,S[a]):bad.setdefault((a,'static',j),[]).append(t)
print('collisions',{k:(v[0],v[-1],len(v)) for k,v in bad.items()},'max step/0.1s',round(jump,2),'max turn deg/0.1s',round(math.degrees(turn),1),tw)
fl=lambda L:'{'+','.join(f'{x:.1f},{z:.1f}' for x,z in L)+'}'
open('data/cars_data.txt','w').write('local ARRIVE = '+fl(arr)+'\nlocal LEAVE = '+fl(dep)+'\n')
