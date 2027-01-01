"""Enemigos de la demo, segunda versión. Cada animación se calcula con una fase u continua.
Cada parte lleva su propio contorno, en un tono oscuro de su color."""
import math
from base import L as Lienzo, PALETAS, rgb
from PIL import Image
import numpy as np
P=PALETAS["presagio"]; INV={rgb(v):k for k,v in P.items()}; TAU=math.tau
OSC=lambda n: {"w":"w0","m":"m0","s":"s0","g":"h0","a":"a0","sk":"h0","h":"h0","l":"s1","r":"r0","k":"k"}[n.rstrip("01234")]
class L(Lienzo):
    def __init__(s,w,h): super().__init__(w,h,P)
    def px(s,x,y,c): super().px(math.floor(x),math.floor(y),c)
    def r(s,x,y,w,h,c): super().r(math.floor(x),math.floor(y),int(w),int(h),c)
    def contorno(s,c=None):
        orig=s.a.copy(); m=orig[...,3]>0
        for y in range(s.h):
            for x in range(s.w):
                if m[y,x]: continue
                v=[INV[tuple(int(q) for q in orig[j,i,:3])] for i,j in((x,y+1),(x+1,y),(x-1,y),(x,y-1)) if 0<=i<s.w and 0<=j<s.h and m[j,i]]
                if v:
                    d=OSC(v[0]); Lienzo.px(s,x,y,"k" if d==v[0] else d)
        return s
    def lin(s,x0,y0,x1,y1,g,c,luz=None,som=None):
        n=int(max(abs(x1-x0),abs(y1-y0),1))
        horiz=abs(x1-x0)>abs(y1-y0)
        for i in range(n+1):
            x=round(x0+(x1-x0)*i/n); y=round(y0+(y1-y0)*i/n)
            for d in range(g):
                col=luz if d==0 and luz else som if d==g-1 and som and g>1 else c
                s.px(x+(0 if horiz else d),y+(d if horiz else 0),col)
    def sobre(s,o,x=0,y=0): s.pega(o,x,y); return s
M={"H":"h1","h":"h0","J":"h2","S":"sk1","s":"sk0","L":"sk2","g":"g0","G":"g1","Y":"g2","W":"w1","w":"w0","V":"w2","X":"w3","Z":"w4",
   "a":"a0","A":"a1","B":"a2","o":"s1","O":"s2","q":"s0","l":"l0","T":"l1","U":"l2","m":"m1","M":"m2","N":"m3","n":"m0","k":"k"}

DC={"f":["....JHh....","...JJHHh...","...gGGGg...","..JJHHHHh..",".JJHHHHHHh.","JJHHJHHHHHh","GYYGGGGGGgg","HHLLLLLLLHh","HSLLLLLLLSh","HHSLLLLLSHh","..SLLLLLS..","...sSSSs..."],
    "l":["..JHh......",".JJHHh.....","..gGGg.....",".JJHHHHHh..","JJHHHHHHHh.","JHHHJHHHHHh","gGGGGGGGGGg","hhHHsSLLLLL","hhHhsSLLLLL",".hhhsSLLLLLs"[:11],"..hhsSLLLL.","....sssSS.."],
    "e":["....JHh....","...JJHHh...","...gGGGg...","..JJHHHHh..",".JJHHHHHHh.","JJHHHHHHHHh","gGGGYAGGGgg","HHJHHAHHHhh","HHHHHAHHhhh",".HHHABAhhh.","..hhA.Ahh..","....A.A...."]}

sin,cos,pi=math.sin,math.cos,math.pi
def suave(t): return t*t*(3-2*t)
def kf(u,*ps):
    """Claves (momento, valor[, curva]). Curva: s suave, f frena al llegar, a acelera, l lineal."""
    if u<=ps[0][0]: return ps[0][1]
    for a,b in zip(ps,ps[1:]):
        if u<=b[0]:
            t=(u-a[0])/(b[0]-a[0]); c=b[2] if len(b)>2 else "s"
            t={"s":suave(t),"f":1-(1-t)**2,"a":t*t,"l":t}[c]; return a[1]+(b[1]-a[1])*t
    return ps[-1][1]
R_=lambda v:int(math.floor(v+.5))
def ojos(o,x,y,sep,desp,cerr=False,alto=2):
    x=R_(x); y=R_(y)
    for i in(0,sep):
        if cerr: o.r(x+i-(i==0),y+1,2,1,"sk0")
        elif desp: o.r(x+i,y,1,alto,"k")
        else: o.r(x+i-(i==0 and sep>0),y-1,2,1,"r0"); o.r(x+i,y,1,alto,"r2"); o.px(x+i+(1 if i else -1 if sep else 0),y,"r0")
def estrellas(o,x,y,u,r=8):
    for i in range(3):
        t=(u+i/3)*TAU; X,Y=R_(x+cos(t)*r),R_(y+sin(t)*2.2); o.r(X,Y,2,1,"g2"); o.px(X,Y+1,"g1")
def aturdido(o,x,y,sep):
    for i in(0,sep): o.r(x+i,y,2,1,"k"); o.px(x+i+(1 if i==0 else 0),y+1,"k")
def girado(q,x,y,th,fn,rad):
    """Dibuja una forma local (a lo ancho, v hacia abajo desde el enganche) girada th radianes."""
    c,s=cos(th),sin(th)
    for j in range(int(-rad),int(rad)+1):
        for i in range(int(-rad),int(rad)+1):
            dx,dy=R_(x)+i-x,R_(y)+j-y; col=fn(dx*c+dy*s,-dx*s+dy*c)
            if col: q.px(R_(x)+i,R_(y)+j,col)
def papel(esc,brillo=0,ap=False):
    """Farolillo de papel: tapas oscuras, costillas, llama dentro y borla."""
    def fn(a,v):
        a/=esc; v/=esc
        if -.5<=v<1.6: return "w2" if abs(a)<2.2 else None
        if 1.6<=v<10.6:
            w=5.2*math.sqrt(max(0,1-((v-6.1)/5.4)**2))
            if abs(a)>w: return None
            if ap: return "s2" if a<-w*.4 else "s1"
            d=math.hypot(a+.3,(v-6.6)*.8)
            if d<1.1+brillo*.35: return "l2"
            if d<2.1+brillo*.4: return "g2"
            if int(v-1.6)%3==2: return "g0"
            return "g1" if a<w*.62 else "g0"
        if 10.6<=v<12: return "w2" if abs(a)<2.2 else None
        if 12<=v<15: return "r0" if 0 else ("g0" if abs(a)<.7 else None)
    return fn
def farol(o,x,y,th=0,esc=.72,brillo=0):
    q=L(o.w,o.h); girado(q,x,y,th,papel(esc,brillo),15*esc+2); o.sobre(q.contorno())

# ---------- danzante: 64x48, pies en (32,45)
DC["t"]=["....JHh....","...JJHHh...","...gGGGg...","..JJHHHHh..",".JJHHHHHHh.","JJHHHJHHHHh","HGGGGYYGGGg","HHHLLHLLLHh","hHHLLLLLLLh","hHHSLLLLLLh","hhHSLLLLLS.","..hsSSSSs.."]
def pose_danzante(acc,u):
    p=u*TAU
    X=32
    desp=acc=="despierto"; giro=acc=="giro"
    cr=lean=sway=0; flare=0; br=None; falda=8.; la=lb=0; cerr=False; rot=0; am=1.
    if acc in("quieto","despierto"): cr=.9-.9*cos(p); sway=sin(p)*1.2; cerr=desp and .55<u<.7
    elif acc=="andar": cr=-abs(sin(p))*2; sway=sin(p)*1.5; la=max(0,sin(p))*3.4; lb=max(0,-sin(p))*3.4; falda=8+abs(cos(p))*1; am=1.5
    elif acc=="reverencia":
        cr=kf(u,(0,0),(.45,7,"f"),(.72,7),(1,-1,"a")); flare=kf(u,(0,0),(.45,-4),(.75,-5),(1,6,"a")); cerr=.2<u<.8; falda=kf(u,(0,8),(.5,10),(.8,10),(1,9)); rot=kf(u,(0,0),(.7,-.5),(1,.3))
    elif giro: falda=11.3; rot=p; cr=-1+sin(2*p)*.6
    elif acc=="freno":
        cr=kf(u,(0,-1),(.3,4,"f"),(.6,1),(1,0)); lean=kf(u,(0,0),(.25,4,"f"),(.6,-2),(1,0)); flare=kf(u,(0,11),(.35,-7,"f"),(.7,4),(1,0)); falda=kf(u,(0,11),(.4,7,"f"),(.7,9),(1,8))
    elif acc=="mareo": cr=1+sin(2*p); lean=sin(p)*3; sway=sin(p)*1; am=1.3
    return locals()
def danzante(acc,u):
    W,H=64,48; o=L(W,H); X=32; p=u*TAU
    desp,giro,cr,lean,sway,flare,falda,la,lb,cerr,rot,am=[pose_danzante(acc,u)[k] for k in ['desp', 'giro', 'cr', 'lean', 'sway', 'flare', 'falda', 'la', 'lb', 'cerr', 'rot', 'am']]
    Y=14+cr; cx=X+sway
    def cintas(delante):
        q=L(W,H)
        for s in(0,1):
            c1,c0=(("a2","a1"),("l2","l1"))[s]
            if giro:
                for i in range(0,64):
                    t=rot+s*pi-i*.055; r=10+min(i,20)*.28+sin(p*2+i*.1)*.5; yy=Y+16+sin(t)*r*.36+(s*2-1)*1.2+sin(t*2+p)*1.2
                    if (sin(t)>0)==delante: q.r(R_(X-.5+cos(t)*r),R_(yy),2,3 if i<40 else 2 if i<54 else 1,c1 if (i//5)%3 else c0)
            elif delante:
                sx=1 if s else -1
                f=flare if acc!="reverencia" else flare*sx
                for i in range(20):
                    e=1-math.exp(-i/6); k=min(1,abs(f)/16)
                    x=cx-.5+lean*.5+sx*(9+i*.12)+f*e+sin(p-i*.42+s*1.3)*(.4+i*.13)*am; yy=Y+16+i*(1-k*.75)
                    if yy<45: q.r(R_(x)-1,R_(yy),2,2 if k>.25 else 1,c1 if i%6 else c0)
        o.sobre(q.contorno())
    cintas(False)
    q=L(W,H)
    if giro: q.r(31,40,2,4,"sk1"); q.r(31,43,3,2,"g0"); k=cos(p); q.lin(32,40,R_(32+k*5),41,2,"sk0"); q.r(R_(32+k*6),40,2,2,"g0")
    else:
        for x,k,c in((28,R_(la),"sk1"),(34,R_(lb),"sk1")): q.r(x,39,2,5-k,c); q.r(x+1,39,1,5-k,"sk0"); q.r(x-(x<32),43-k,3,2,"g0"); q.px(x-(x<32),43-k,"g1")
    o.sobre(q.contorno())
    q=L(W,H); top=R_(Y+16); bot=39 if giro else min(41,R_(40+max(-1,cr*.35)))
    for y in range(top,bot+1):
        t=(y-top)/max(1,bot-top); w=R_(4+(falda-4)*t**(.55 if giro else .85))
        xc=R_(cx+lean*.5*(1-t)+(sin(p-t*1.5)*1.6*t if acc in("andar","mareo") else 0)+(flare*.18*t if acc=="freno" else 0))
        for i in range(-w,w):
            v=(i+w)/(2*w); pl=sin(v*9+rot*2+(sin(p)*.8 if not giro else 0))
            q.px(xc+i,y,"a2" if v<.3 and pl>-.3 else "a1" if pl>-.45 and v<.85 else "a0")
            if y==bot-1: q.px(xc+i,y,"g1" if v<.5 else "g0")
            if y==bot: q.px(xc+i,y,"l2" if (i+w+R_(rot/TAU*16))%4<2 else "l1")
    o.sobre(q.contorno())
    tx=R_(cx-4+lean*.6); ty=R_(Y+12); q=L(W,H)
    esp=giro and .3<u<.7
    for j,r in enumerate(["UUTTTTl","UUYTTTl",".UUYTl.",".SUTYs.","GYGGGgg"] if not esp else ["UTTTTll","UTTTTll",".UTTTl.",".SSSss.","GGGGGgg"]): q.txt(tx,ty+j,[r],M)
    o.sobre(q.contorno())
    # brazos: hombro + mano con retardo
    q=L(W,H)
    if giro:
        for s in(0,1):
            t=rot+s*pi; q.lin(X-1+cos(t)*3,ty+1,X-1+cos(t)*11,ty+sin(t)*3,2,"sk1","sk2","sk0"); q.r(R_(X-1+cos(t)*11),R_(ty+sin(t)*3),2,3,"g1")
    else:
        if acc=="reverencia": a1=kf(u,(0,1.1),(.3,-.3),(.6,.5),(1,.1)); a2=kf(u,(0,1.1),(.3,-1.1),(.65,-.9),(1,.0))
        elif acc=="freno": a1=kf(u,(0,0),(.35,-.9,"f"),(.7,.9),(1,1.1)); a2=kf(u,(0,0),(.35,.3,"f"),(.7,.9),(1,1.1))
        elif acc=="mareo": a1=-.35+sin(p+.7)*.5; a2=-.35-sin(p+.7)*.5
        elif acc=="andar": a1=1.15+sin(p)*.35; a2=1.15-sin(p)*.35
        else: a1=a2=1.12+sin(p-.6)*.12
        for sx,a,c in((-1,a1,("sk2","sk2","sk1")),(1,a2,("sk1","sk1","sk0"))):
            x0=tx+(0 if sx<0 else 6); x1=x0+sx*cos(a)*6.5; y1=ty+1+sin(a)*6.5
            q.lin(x0-(sx<0),ty+1,x1-(sx<0),y1,2,*c); q.r(R_(x1)-1,R_(y1),3,1,"g1" if sx<0 else "g0")
    o.sobre(q.contorno())
    v,fl,dx="f",False,0
    if giro: v,fl=[("f",0),("t",0),("l",0),("l",0),("e",0),("l",1),("l",1),("t",1)][int(u*8)%8]
    hx=R_(cx-5.5+lean+ (sin(p-.5)*.6 if acc=="andar" else 0)); hy=R_(Y+kf(u,(0,0),(.5,2.4),(.75,2.4),(1,0)) if acc=="reverencia" else Y+ (.5-.5*cos(p-.8) if acc in("quieto","despierto") else 0))
    q=L(W,H); q.txt(hx,hy,DC[v],M,fl); q.contorno()
    if v=="f":
        if acc=="mareo":
            for x in(3,7): q.px(hx+x,hy+8,"k"); q.px(hx+x+1,hy+7,"k"); q.px(hx+x,hy+7,"k")
            q.r(hx+4,hy+10,2,1,"sk0")
        else: ojos(q,hx+3,hy+7,4,desp,cerr)
        if desp: q.r(hx+4,hy+10,3,1,"sk0")
    elif v=="t": ojos(q,hx+(5 if not fl else 2),hy+7,3,desp)
    elif v=="l": ojos(q,hx+(8 if not fl else 2),hy+7,0,desp)
    o.sobre(q); cintas(True)
    if acc=="mareo": estrellas(o,cx+lean,hy+1,u)
    return o

# ---------- farolero: 64x48, pies en (32,45)
def pose_farolero(acc,u):
    p=u*TAU
    desp=acc=='despierto'; K=None
    cr=lean=0; ang=-.08; va=0; la=lb=0; lanz=acc=="lanzar"; hyp=0
    if acc in("quieto","despierto"): cr=.9-.9*cos(p); ang=-.08+sin(p-.5)*.05; va=sin(p-1.4)*.16
    elif acc=="andar": cr=-abs(sin(p))*1.8; lean=sin(p)*1.3; la=max(0,sin(p))*3.4; lb=max(0,-sin(p))*3.4; ang=-.08+sin(p-.6)*.11; va=sin(p-1.5)*.38
    elif lanz:
        K=lambda t:kf(t,(0,-.08),(.1,.12),(.36,-1.42,"f"),(.46,-1.5),(.56,.62,"a"),(.64,.86,"f"),(.8,.1),(.9,-.16),(1,-.08))
        ang=K(u); va=max(-1.1,min(1.1,-(K(u+.01)-K(u-.05))*1.1)); cr=kf(u,(0,0),(.12,2.5),(.38,-2,"f"),(.47,-2),(.58,3.5,"a"),(.75,1),(1,0)); lean=kf(u,(0,0),(.36,-3.2,"f"),(.47,-3.2),(.58,4,"a"),(.72,2.4),(1,0))
        hyp=kf(u,(0,0),(.36,-6,"f"),(.47,-6),(.58,1,"a"),(1,0))
    elif acc=="mareo": cr=1.5+sin(2*p); lean=sin(p)*3.5; ang=.16+sin(p-.7)*.16; va=sin(p-1.5)*.5
    return locals()
def farolero(acc,u):
    W,H=64,48; o=L(W,H); p=u*TAU; desp=acc=="despierto"
    cr,lean,ang,va,la,lb,lanz,hyp,K=[pose_farolero(acc,u)[k] for k in ['cr', 'lean', 'ang', 'va', 'la', 'lb', 'lanz', 'hyp', 'K']]
    y=12+cr
    q=L(W,H)
    for x,k in((29,R_(la)),(33,R_(lb))):
        q.r(x,34,2,9-k,"s1"); q.r(x+1,34,1,9-k,"s0"); q.r(x-1,42-k,3,3,"w1"); q.r(x-1,42-k,2,1,"w2")
    if lanz and lean>2: q.r(36,42,3,3,"w1")
    o.sobre(q.contorno())
    q=L(W,H); y0=R_(y+11); n=42-y0-2
    for j in range(n):
        t=j/n; w=4 if t<.5 else 4+int((t-.5)*5); dx=R_(lean*(1-t)*.7 + (sin(p-1.2-t)*1.6*max(0,t-.4) if acc=="andar" else -va*2.2*max(0,t-.5)))
        for i in range(-w,w+1): q.px(32+dx+i,y0+j,"m3" if i==-w and t<.8 else "m2" if i<1 else "m1")
        if t>.6: q.px(32+dx,y0+j,"m0")
        if j in(2,5): q.px(31+dx,y0+j,"g1"); q.px(33+dx,y0+j,"g0")
        if j==8: q.r(28+dx,y0+j,9,1,"w1"); q.r(31+dx,y0+j,2,1,"g1")
        if j==0: q.r(29+dx,y0,7,1,"l1")
        if j==1: q.r(30+dx,y0+1,4,1,"l0")
    o.sobre(q.contorno())
    sx=32+lean*.7; hx,hy=sx+5,y+12.5+hyp
    punta=lambda d,a=None:(hx+cos(ang if a is None else a)*d,hy+sin(ang if a is None else a)*d)
    atras=-25 if not lanz else kf(u,(0,-25),(.25,-14),(.75,-14),(1,-25))
    (x0,yy0),(x1,yy1)=punta(atras),punta(19)
    # barrido: arco que deja la punta al pasar deprisa
    if lanz and .48<u<.68:
        q=L(W,H); a0=K(u-.09)
        for i in range(60):
            a=a0+(ang-a0)*i/59
            for d in range(15,21):
                if i/59>(.15+(20-d)*.1): q.px(*map(R_,punta(d,a)),"g2" if i>44 else "g1" if i>24 else "g0")
        o.sobre(q)
    q=L(W,H); q.lin(x0,yy0,x1,yy1,2,"w3","w4","w2"); o.sobre(q.contorno())
    suelto=lanz and .54<u<.9
    for i,d in enumerate([atras+2,atras+10,9,18]):
        if suelto and i==3: continue
        x,yy=punta(d); e=.66
        if lanz and u>=.9 and i==3: e=.66*(u-.9)/.1+.1
        if lanz and i in(0,1) and -14-atras<3 and i==1: continue
        farol(o,min(W-5,max(4,x)),yy+1,va+sin(p*1+i)*.07,e,.5*sin(p*2+i*2))
    q=L(W,H); bx=sx-5
    if lanz: mx,my=punta(-8); q.lin(bx-1,y+13,mx,my,2,"m2","m3","m2"); q.r(R_(mx)-1,R_(my),3,2,"sk1")
    else: k=sin(p)*(2 if acc=="andar" else .5); q.lin(bx-1,y+12,bx-2-k*.5,y+18+k*.5,2,"m2","m3","m2"); q.r(R_(bx-2-k*.5),R_(y+19+k*.5),2,2,"sk1")
    q.lin(sx+4,y+13,hx,hy+1,2,"m1","m2","m0"); q.r(R_(hx)-1,R_(hy)-1,3,3,"sk1"); q.px(R_(hx)-1,R_(hy)-1,"sk2")
    o.sobre(q.contorno())
    q=L(W,H); X=R_(28+lean); Yh=R_(y+(.5-.5*cos(p-.8) if not lanz and acc!="andar" else 0))
    for j,f in enumerate(["..wWVV...","..WVVV...","..WVVVw..","..gGGgg..","wWVVVVVWw",".oLLLLSo.",".oLLLLSo.",".SLLLLSs.","..LLLSS..","..LLSSs..","...SSs..."]): q.txt(X+(R_(-va*1.6) if j<2 else 0),Yh+j,[f],M)
    q.contorno(); aturdido(q,X+2,Yh+6,3) if acc=="mareo" else ojos(q,X+3,Yh+6,3,desp,(desp and .55<u<.7) or (lanz and .05<u<.14)); q.r(X+2,Yh+9,2,1,"s1"); q.r(X+5,Yh+9,2,1,"s1")
    if desp: q.r(X+4,Yh+10,2,1,"sk0")
    if lanz and .5<u<.7: q.r(X+4,Yh+10,2,1,"k")
    o.sobre(q)
    if acc=="mareo": estrellas(o,X+4,Yh+2,u,9)
    return o

# ---------- tamborilera: 64x48, pies en (32,45)
def pose_tamborilera(acc,u):
    p=u*TAU
    toca=acc=='tocar'; mal=acc=='sin_ritmo'
    cr=sway=0; la=lb=0; ai=ad=0.; gi=gd=0.
    if acc in("quieto","despierto"): cr=.9-.9*cos(p); sway=sin(p)*.8
    elif acc=="andar": cr=-abs(sin(p))*2; sway=sin(p)*2; la=max(0,sin(p))*3; lb=max(0,-sin(p))*3
    elif toca:
        br=lambda t:kf(t%1,(0,0),(.1,.35,"f"),(.5,1),(.78,1.12),(1,0,"a")); ai=br(u); ad=br(u+.5)
        gi=max(0,1-(u%1)/.22); gd=max(0,1-((u+.5)%1)/.22); g=max(gi,gd); cr=g*2.2-1.1; sway=(ai-ad)*-1.5
    elif mal: cr=1+sin(2*p)*.8; sway=sin(p)*3
    return locals()
def tamborilera(acc,u):
    W,H=64,48; o=L(W,H); p=u*TAU; desp=acc=="despierto"; toca=acc=="tocar"; mal=acc=="sin_ritmo"
    cr,sway,la,lb,ai,ad,gi,gd=[pose_tamborilera(acc,u)[k] for k in ['cr', 'sway', 'la', 'lb', 'ai', 'ad', 'gi', 'gd']]
    y=18+cr; g=max(gi,gd); gx=-4.5 if gi>gd else 4.5
    q=L(W,H)
    for x,k in((27,R_(la)),(34,R_(lb))): q.r(x,40,3,4-k,"h1"); q.r(x-(x<32),42-k,4,3,"w1"); q.r(x-(x<32),42-k,2,1,"w2")
    o.sobre(q.contorno())
    cx=32+sway; q=L(W,H)
    for j in range(10):
        w=5+j//3
        for i in range(-w,w+1): q.px(R_(cx)+i,R_(y)+12+j,"l1" if i<-1 else "l0")
    o.sobre(q.contorno())
    lag=sin(p-1.1)*1.4 if not toca else g*1.8-.9; hx=R_(cx-7+sway*.4); hy=R_(y+(.5-.5*cos(p-.8) if not toca else 0)); q=L(W,H)
    for s in(-1,1):
        mx,my=hx+6.5+s*8+(sway*-.3),hy+1.5-lag*(.6 if not mal else s*.9); q.elipse(mx,my,3,3,"g0"); q.elipse(mx-.5,my-.5,1.7,1.7,"g1")
    o.sobre(q.contorno()); q=L(W,H)
    C={"J":"g1","H":"g0","h":"h1","L":"sk2","S":"sk1","s":"sk0"}
    q.txt(hx,hy,["....JJHHH....","..JJJHHHHHH..",".JJJHHHHHHHh.",".JJHHHHHHHHh.","JJHHHJHHHHHHh","JHHLHHLLHHLhh","HHLLLLLLLLLhh","HSLLLLLLLLLSh","HSLLLLLLLLLSh",".SLLLLLLLLLS.","..SSLLLLLSS..","....sSSSs...."],C); q.contorno()
    if mal:
        for x in(3,8): q.px(hx+x,hy+6,"k"); q.px(hx+x+1,hy+7,"k"); q.px(hx+x,hy+8,"k") if x==3 else q.px(hx+x+1,hy+6,"k")
        q.elipse(hx+6.5,hy+10,1,1,"sk0")
    else:
        ojos(q,hx+3,hy+6,6,desp,desp and .55<u<.7)
        if desp: q.r(hx+5,hy+10,3,1,"sk0")
        elif toca: q.r(hx+5,hy+10,3 if g<.4 else 2,1 if g<.4 else 2,"h0")
    o.sobre(q)
    # tambor: se aplasta con el golpe y se recupera
    sq=g*1.8; ty=R_(y+14+sq*.6) if not toca else R_(32+sq); wb=12+(g>.35); q=L(W,H); cT=32+(sway*.5 if acc!="tocar" else 0); cT=R_(cT); Ht=45-ty-3
    for j in range(Ht):
        w=wb if 2<j<Ht-2 else wb-1
        for i in range(-w,w):
            v=(i+w)/(2*w); q.px(cT+i,ty+3+j+R_(2.4*math.sqrt(max(0,1-(i/w)**2))),"w3" if v<.25 else "w2" if v<.72 else "w1")
    for i in range(-wb+1,wb-1):
        arc=R_(2.4*math.sqrt(max(0,1-(i/wb)**2))); z=abs((i+12)%8-4)
        q.px(cT+i,ty+5+arc+z*max(.5,1-g*.4)//1,"g1" if i<2 else "g0"); q.px(cT+i,ty+4+arc,"a1" if i<3 else "a0"); q.px(cT+i,ty+Ht+1+arc,"a1" if i<3 else "a0")
    q.elipse(cT-.5,ty+2.5,wb,3.6,"a1"); q.elipse(cT-.5,ty+2,wb-1.4,2.8,"l2"); q.elipse(cT+1,ty+2.6,wb-3.5,2,"l1")
    if g>0: q.elipse(cT-.5+gx,ty+2,1.5+(1-g)*4,.8+(1-g)*1.2,"l0"); q.elipse(cT-.5+gx,ty+2,.5+(1-g)*3,.4+(1-g)*.8,"l2")
    o.sobre(q.contorno())
    q=L(W,H)
    for s,a in((-1,ai),(1,ad)):
        sx,sy=cx+s*6,y+13
        if mal: mx,my=32+s*(14+sin(p+s)*1),y+17+sin(p*2+s)*1.5
        elif toca: mx,my=cT+s*(12+a*1.5),ty+1-a*9
        else: mx,my=32+s*12+sway*.6,y+14.5
        q.lin(sx-(s<0),sy,mx,my,2,"l1" if s<0 else "l0"); q.r(R_(mx)-1,R_(my)-1,3,3,"sk2" if s<0 else "sk1")
        if not mal:
            th=(pi/2 if s<0 else pi/2)+0; an=kf(a,(0,.12),(1.12,-1.5)) if toca else .05+sin(p)*.1
            bx,by=mx-s*cos(an)*8,my+sin(an)*8; q.lin(mx,my,bx,by,1,"w4"); q.r(R_(bx)-1,R_(by)-1,3,2,"l2")
    o.sobre(q.contorno())
    if toca and g>.3:  # el golpe salta
        for k in range(5):
            a=-pi/2+(k-2)*.55; d=3+(1-g)*9; o.r(R_(cT+gx+cos(a)*d*1.2),R_(ty+1+sin(a)*d*.7),1,1 if k%2 else 2,"r3" if g>.6 else "r2")
    if mal: estrellas(o,cx+sway*.4,hy-1,u,10)
    return o

# ---------- pregonero (jefe): 144x112, pies en (72,108)
CAMPANA=[2,4,5,6,6,6,7,7,7,8,8,9,11,11,10]
def campana(a,v):
    i=int(v)
    if v<-3.5: return None
    if v<0: return "w2" if abs(a)<1.6 else None
    if i<15:
        w=CAMPANA[i]; k=(a+w)/(2*w)
        if k<0 or k>1: return None
        if i in(4,11): return "g0"
        return "g2" if .14<k<.3 else "g1" if k<.62 else "g0"
def pose_pregonero(acc,u):
    p=u*TAU
    desp=acc=='despierto'; an=acc=='andar'; cam=acc=='campana'; emb=acc=='embestida'; pre=acc=='preparar'; fre=acc=='freno'; A=None
    cr=lean=sway=0; la=lb=0; aire=0; brazo=1.35; rr=17; th=0; bad=0; grito=0; mano=None; panza=0
    if acc in("quieto","despierto"): cr=1-cos(p); panza=.5-.5*cos(p-.5); brazo=1.35+sin(p-.8)*.05; th=sin(p-1.5)*.14; bad=sin(p-2)*.35
    elif an: cr=-abs(sin(p))*3; sway=sin(p)*3; la=max(0,sin(p))*5; lb=max(0,-sin(p))*5; brazo=1.3+sin(p)*.16; th=sin(p-1)*.32; bad=sin(p-1.9)*.6; panza=abs(cos(p))
    elif cam:
        A=lambda t:kf(t,(0,1.35),(.1,1.6),(.3,-1.25,"f"),(.38,-1.35),(.48,.75,"a"),(.54,.55),(.9,1.1),(1,1.35)); brazo=A(u)
        sac=lambda t:sin((t-.48)*TAU*6)*math.exp(-(t-.48)*6)*.9 if t>.48 else 0
        th=kf(u,(0,0),(.1,.3),(.3,2.7,"f"),(.38,2.95),(.48,-.55,"a"),(.52,0))*(1 if u<.52 else 0)*-1+sac(u); bad=sin((u-.5)*TAU*6)*math.exp(-max(0,u-.48)*5)*1 if u>.48 else -.3
        cr=kf(u,(0,0),(.12,3.5),(.3,-3,"f"),(.38,-3),(.49,5,"a"),(.62,2),(1,0)); lean=kf(u,(0,0),(.3,-4,"f"),(.38,-4),(.49,5,"a"),(.65,2),(1,0)); grito=kf(u,(.38,0),(.48,1),(.8,1),(.92,0)); sway=sac(u)*1.2
    elif pre: cr=kf(u,(0,0),(.5,6,"f"),(1,7)); lean=kf(u,(0,0),(.6,-7,"f"),(1,-8)); brazo=kf(u,(0,1.35),(.6,1.9,"f"),(1,2)); th=kf(u,(0,0),(.4,.5),(1,-.1)); la=kf(u,(0,0),(.35,5),(.55,0),(.8,5),(1,0)); bad=.3
    elif emb: cr=3-abs(sin(p))*4; lean=9+sin(2*p); sway=sin(p)*1.5; la=max(0,sin(p))*8; lb=max(0,-sin(p))*8; brazo=2.3+sin(p)*.25; th=.9+sin(2*p)*.25; grito=1; bad=.8
    elif fre: cr=kf(u,(0,3),(.3,8,"f"),(.65,-1),(1,0)); lean=kf(u,(0,9),(.3,-6,"f"),(.7,2),(1,0)); brazo=kf(u,(0,2.3),(.35,.5,"f"),(.75,1.5),(1,1.35)); th=kf(u,(0,.9),(.35,-1.1,"f"),(.7,.4),(1,0)); bad=-.5; grito=kf(u,(0,1),(.4,0))
    elif acc=="mareo": cr=2.5+sin(2*p)*1.5; lean=sin(p)*6; sway=sin(p)*1.5; brazo=1.35-sin(p-.6)*.2; th=sin(p-1.4)*.6; bad=sin(p-2.2)*.7; panza=.5+.5*sin(2*p)
    return locals()
def pregonero(acc,u):
    W,H=144,112; o=L(W,H); c=72; p=u*TAU; desp=acc=="despierto"; an=acc=="andar"; cam=acc=="campana"; emb=acc=="embestida"; pre=acc=="preparar"; fre=acc=="freno"
    cr,lean,sway,la,lb,brazo,rr,th,bad,grito,panza,A=[pose_pregonero(acc,u)[k] for k in ['cr', 'lean', 'sway', 'la', 'lb', 'brazo', 'rr', 'th', 'bad', 'grito', 'panza', 'A']]
    y=49+cr
    L_=lambda f: lean*f+sway
    # pergamino
    hx=49+L_(.8)-(emb and 5); hy=y+30-(emb and 7)-(pre and kf(u,(0,0),(1,4))); q=L(W,H)
    q_w=4; cola=18-R_(8*emb); pts=[]
    vuela=(18 if emb else kf(u,(0,18),(.5,0)) if fre else 0)
    for i in range(0,58):
        yy=hy+1+i*(.72 if vuela>9 else 1)
        if yy>103: break
        x=hx-4-sin(i*.16+p)*1.5-i*.1-vuela*(1-math.exp(-i/22))*1.3-L_(.2); pts.append((x,yy))
    for x,yy in pts: x=R_(x); q.r(x-4,R_(yy),10,2,"l1"); q.r(x-4,R_(yy),2,2,"l2"); q.r(x+5,R_(yy),1,2,"l0")
    ex=pts[-1][0]
    for i in range(cola):
        yy=104+R_(sin(i*.5+p)*1); q.r(R_(ex)-4-i,yy,9 if i==0 else 1,3,"l1"); q.px(R_(ex)-4-i,yy,"l2")
    q.elipse(R_(ex)-cola-4,104,3,3,"l1"); q.elipse(R_(ex)-cola-4,104,1.4,1.4,"l0"); q.r(hx-9,hy-1,13,3,"g0"); q.r(hx-9,hy-1,13,1,"g1")
    def r_(x,yy,w,h,cc): q.r(R_(x),R_(yy),w,h,cc)
    o.sobre(q.contorno())
    q=L(W,H)
    for x,k in((60,R_(la)),(75,R_(lb))):
        x+=R_(sway*.3); q.r(x,88,9,13-k,"l1"); q.r(x,88,3,13-k,"l2"); q.r(x+7,88,2,13-k,"l0")
        q.r(x-1,98-k,11,10,"w1"); q.r(x-1,98-k,4,9,"w2"); q.r(x-2,105-k,12,3,"w1"); q.r(x-2,105-k,6,1,"w2"); q.r(x+1,101-k,5,2,"g1")
    o.sobre(q.contorno())
    def manga(x0,y0,x1,y1,claro):
        q=L(W,H); q.lin(x0,y0,x1,y1,8,"h1","h2" if claro else None,"h0"); o.sobre(q.contorno()); q=L(W,H); X,Y=R_(x1),R_(y1)
        q.r(X-1,Y-1,10,4,"g0"); q.r(X-1,Y-1,6,1,"g1"); q.r(X,Y+3,8,6,"l2" if claro else "l1"); q.r(X+6,Y+3,2,6,"l0"); o.sobre(q.contorno())
    q=L(W,H); y0=R_(y+13); n=max(30,97-y0)
    for j in range(n):
        t=j/n; w=12+(10+panza)*sin(min(1,t*1.55)*pi/2) if t<.72 else 22+panza+3*(t-.72)/.28; w=R_(w); yy=y0+j
        fal=(sin(p-1.6)*2.2*max(0,t-.55)/.45 if an or emb else -lean*.25*max(0,t-.6)/.4); x=R_(c+L_(1-t)+fal)
        for i in range(-w,w): v=(i+w)/(2*w); q.px(x+i,yy,"h2" if v<.13 else "h1" if v<.72 else "h0")
        v=min(9,2+j//2) if t<.66 else max(2,9-R_((t-.66)*n)); v+= R_(panza*.6) if .2<t<.7 else 0
        for i in range(-v,v): q.px(x+i,yy,"a2" if i<-v+2 and t<.6 else "a1" if i<v*.5 else "a0")
        q.r(x-v-2,yy,2,1,"g1"); q.r(x+v,yy,2,1,"g0")
        if 5<=j<24 and j%5<2: q.r(x-1,yy,2,1,"g2" if j%5==0 else "g1")
        if j<25: b=R_(j*1.05); q.r(x-13+b,yy,4,2,"g1" if j<15 else "g0")
        if j==R_(n*.66): q.r(x-w+2,yy,2*w-4,1,"h0")
        if j==R_(n*.76): q.r(x-17,yy,6,1,"g1"); q.r(x+11,yy,6,1,"g0")
    o.sobre(q.contorno())
    hom=R_(L_(1)); manga(c-23+hom,y+17,hx-4,hy-9,True)
    q=L(W,H); fl=R_(sin(p-1.2)*.8 if an or emb else 0)
    for x in(c-23+hom,c+11+hom):
        Y=R_(y); q.elipse(x+5.5,Y+16,7.5,3.6,"g0"); q.elipse(x+4.5,Y+15.3,5.5,2.4,"g1"); q.r(x+2,Y+14,4,1,"g2")
        for i in range(0,14,2): q.r(x-1+i+fl,Y+19,1,3,"g1" if i<7 else "g0")
    o.sobre(q.contorno())
    # cabeza
    C=R_(c+L_(1.25)); hyc=R_(y-3+(.7-.7*cos(p-.9) if acc in("quieto","despierto") else 0)+(3 if emb else kf(u,(0,0),(1,3)) if pre else 0)); q=L(W,H)
    q.elipse(C-.5,hyc+10,11,9.5,"sk1"); q.elipse(C-2,hyc+9,9,8,"sk2"); q.r(C-12,hyc+7,2,5,"sk1"); q.r(C+10,hyc+7,2,5,"sk0"); q.contorno()
    q2=L(W,H); gr=R_(grito*2)
    for j in range(13+gr):
        w=[11,11,11,11,11,10,10,9,8,7,5,4,2][max(0,j-gr) if j>4 else j]; bx=R_((sin(p-1.8)*1.6 if an or emb else -lean*.15)*j/13)
        for i in range(-w,w):
            if j<3 and abs(i)<9: continue
            q2.px(C+bx+i,hyc+9+j,"l0" if i<-w+3 or (i+j*2)%7==0 and i<2 else "s2" if i<w-4 else "s1")
    q2.contorno(); q.sobre(q2); (q.r(C-7,hyc+7,4,1,"k"),q.r(C-6,hyc+6,2,1,"k"),q.r(C+2,hyc+7,4,1,"k"),q.r(C+3,hyc+6,2,1,"k")) if acc=="mareo" else ojos(q,C-5,hyc+6,8,desp,(desp and .55<u<.7) or (pre and u<.2),3)
    if not desp and acc!="mareo":
        for s in(-1,1): q.lin(C-6 if s<0 else C+5,hyc+4,C-3 if s<0 else C+2,hyc+5,2,"s1")
    else: q.r(C-7,hyc+3,4,1,"s1"); q.r(C+2,hyc+3,4,1,"s1")
    q.r(C-2,hyc+8,4,4,"sk1"); q.r(C-2,hyc+8,2,3,"sk2"); q.r(C-1,hyc+11,3,1,"sk0")
    alza=R_(grito*1.4)
    for s in(-1,1):
        for i in range(8): q.r(C+(i if s>0 else -1-i),hyc+12+(0 if i<5 else -(i-4)//2)-(alza if i>2 else 0),1,3 if i<5 else 2,"l2" if s<0 else "l1")
    q.r(C-3-(grito>.5),hyc+15,6+2*(grito>.5),1+R_(grito*4),"k")
    if grito>.5: q.r(C-2,hyc+18,4,2,"sk0")
    o.sobre(q)
    q=L(W,H); salto=R_(max(0,-cr)*.35+(kf(u,(.46,0),(.52,3),(.62,0)) if cam else 0)); t=hyc-9-salto; C2=C-R_(lean*.08)
    for j in range(13):
        w=[5,8,10,12,13,15,16,18,19,20,20,18,13][j]
        for i in range(-w,w): q.px(C2+i,t+j,"m2" if i<-w*.35 and j>1 else "m1" if i<w*.5 else "m0")
        q.px(C2-w,t+j,"g1"); q.px(C2+w-1,t+j,"g0")
    q.r(C2-13,t+12,26,1,"g0"); q.elipse(C2-.5,t+6,3,3,"g1"); q.elipse(C2-1,t+5.5,1.4,1.4,"g2"); q.contorno()
    q2=L(W,H); vx=-lean*.5-(sin(p-1.3)*2.5 if an or emb else 0)
    for i in range(14): k=i/13; q2.elipse(C2+2+i*.9+vx*k*k,t-1-sin(i*.25)*7+sin(p-k*3)*1.6*k-vx*.15*k,2.3-k,2,"a2" if i%3 else "l2")
    q.sobre(q2.contorno()); o.sobre(q)
    # brazo y campana
    sx,sy=c+14+hom,y+18; X=sx+cos(brazo)*rr*.9+2; Y=sy+sin(brazo)*rr*(1 if brazo>0 else 1.25)-4; manga(sx,sy,X,Y,False)
    bx,by=X+4,Y+9.5
    if brazo<-.3: by=Y+6
    if cam and .4<u<.58:  # estela del golpe
        q=L(W,H)
        for i in range(70):
            a=A(u-.1)+(brazo-A(u-.1))*i/69
            for d in range(24,34):
                if i/69>.1+(33-d)*.07: q.px(sx-1+cos(a)*d,sy+4+sin(a)*d,"g2" if i>55 else "g1" if i>30 else "g0")
        o.sobre(q)
    q=L(W,H); girado(q,bx+sin(th+bad)*-13.5,by+cos(th+bad*.5)*14,0,lambda a,v:"w2" if a*a+v*v<5.5 else None,4); girado(q,bx,by,th,campana,21); o.sobre(q.contorno())
    q=L(W,H); q.r(R_(X)+1,R_(Y)+4,6,4,"l1"); q.r(R_(X)+1,R_(Y)+4,6,1,"l2"); o.sobre(q)
    if acc=="mareo": estrellas(o,C,hyc-2,u,20)
    if cam and .48<u<.75:
        k=(u-.48)/.27
        for s in(-1,1):
            for m in(0,1):
                r=13+k*9+m*4
                for i in range(-9,10):
                    a=i*.07; o.px(R_(bx-sin(th)*9+s*cos(a)*r),R_(by+9+sin(a)*r),"r3" if m==0 and k<.5 else "r2" if m==0 else "r1")
    return o

# ---------- comunes a los cuatro
MAR={"tamborilera":"sin_ritmo"}
CARA={"danzante":(32,22),"farolero":(32,19),"tamborilera":(32,25),"pregonero":(72,54)}
def comun(nombre,fn):
    """Añade a un personaje las animaciones de golpe recibido y de despertar."""
    X,Yc=CARA[nombre]; G=2.2 if nombre=="pregonero" else 1
    def f(acc,u):
        if acc=="golpeado":
            o=fn(MAR.get(nombre,"mareo"),.25); dx=R_(kf(u,(0,0),(.25,4,"f"),(.6,2),(1,0))*G**.5); n=L(o.w,o.h); m=o.a[...,3]>0
            if u<.4: o.a[m]=(*rgb(P["l2" if u<.15 else "sk2"]),255) # destello
            n.pega(o,dx,0); return n
        if acc=="despertar":
            o=fn(MAR.get(nombre,"mareo"),u*1.6) if u<.38 else fn("despierto",.62 if u<.72 else .9)
            k=(u-.2)/.8
            if k>0:
                for i in range(16): # la magia sale en hilos rojos y se deshace
                    v=k*1.5-(i%8)*.07
                    if 0<v<1:
                        a=i*TAU/16; x=X+cos(a)*(5+v*11)*G+sin(v*6+i)*1.5; y=Yc+sin(a)*5*G-v*16*G
                        o.r(R_(x),R_(y),1+(v<.5),1+(v<.5)*(1+(G>1)),"r3" if v<.25 else "r2" if v<.6 else "r1")
            if .36<u<.66:
                r=(u-.36)/.3; 
                for i in range(120):
                    a=i*TAU/120
                    if i%5: o.px(R_(X+cos(a)*(6+r*16)*G),R_(Yc+sin(a)*(5+r*12)*G),"l2" if r<.4 else "g2")
            return o
        return fn(acc,u)
    return f
# ---------- efectos
def farolillo(u):
    """Farolillo en vuelo, una vuelta completa. 32x32, centro en (16,16)."""
    o=L(32,32); th=u*TAU; farol(o,16+sin(th)*8,16-cos(th)*8,th,1.3,sin(u*TAU*2)); return o
def estela(u):
    """Una brasa que queda atrás y se apaga. 16x16."""
    o=L(16,16); r=3.6*(1-u)**.8+.3; x,y=7.5+sin(u*6)*1.2,9-u*5
    o.elipse(x,y,r,r,"g1" if u<.55 else "g0" if u<.8 else "h2"); 
    if u<.5: o.elipse(x-.3,y+.3,r*.55,r*.55,"g2")
    if u<.25: o.px(R_(x),R_(y),"l2")
    if u>.3: o.px(R_(x+3-u*2),R_(y-4),"g1")
    return o
def llamas(o,cx,cy,u,fza,sem=0,rx=17):
    """Fuego vivo: lenguas que nacen, suben y se cortan."""
    N=9
    for y in range(cy-30,cy+1):
        for x in range(int(cx-rx-6),int(cx+rx+7)):
            best=0
            for i in range(N):
                k=(i-(N-1)/2)/((N-1)/2); ph=i*2.4+sem; h=(9+14*(1-k*k))*(.62+.38*sin(u*TAU*(1+i%2)+ph))*fza
                if h<2: continue
                t=(cy-y)/h
                if t>1: continue
                xc=cx+k*rx*.86+sin(u*TAU+ph-t*3.2)*2.6*t; w=(4.3*fza+.6)*(1-t)**.75*(1 if t>.12 else .8)
                d=abs(x-xc)/max(.1,w)
                if d<1: best=max(best,(1-d*d)*(1-t*.72))
            if best>.0: o.px(x,y,"l2" if best>.9 and y>cy-5 else "g2" if best>.62 else "g1" if best>.3 else "g0")
def charco(o,cx,cy,rx,f=1):
    o.elipse(cx,cy,rx,rx*.33,"h0"); o.elipse(cx,cy,rx*.86,rx*.27,"g0" if f>.3 else "h1"); 
    if f>.5: o.elipse(cx,cy,rx*.64,rx*.19,"g1")
def chispas(o,cx,cy,u,n,alto):
    for i in range(n):
        k=(u+i*.618)%1; x=cx+((i*37)%33-16)+sin(k*7+i)*2; o.px(R_(x),R_(cy-4-k*alto),"g2" if k<.35 else "g1" if k<.7 else "g0")
def fuego(u):
    """Charco de fuego en bucle. 48x48, centro del suelo en (24,40)."""
    o=L(48,48); charco(o,23.5,40,19); q=L(48,48); llamas(q,23.5,41,u,.92); o.sobre(q); chispas(o,23.5,38,u,7,30); return o
def apagado(u):
    o=L(48,48); charco(o,23.5,40,19-u*4,1-u); q=L(48,48); llamas(q,23.5,41,u,.92*(1-u)**1.2); o.sobre(q)
    for i in range(5):
        k=u*(.7+i*.1); x=14+i*5+sin(k*6+i)*2; r=2.6*sin(min(1,k)*pi)
        if u>.25 and r>.6: o.elipse(x,38-k*26,r,r,"s2" if i%2 else "s1")
    return o
def estallido(u):
    """El farolillo revienta: fogonazo, papel por el aire y fuego que prende. 64x64, suelo en (32,52)."""
    o=L(64,64); cx,cy=31.5,52
    charco(o,cx,cy,5+14*min(1,u*2.2),1)
    if u<.5:
        r=8+30*math.sqrt(u*2); 
        for i in range(260):
            a=i*TAU/260; 
            if sin(a*7)>-.55+u*1.3: o.r(R_(cx+cos(a)*r),R_(cy-3+sin(a)*r*.36),2 if u<.2 else 1,1,"l2" if u<.16 else "g2" if u<.3 else "g1")
    q=L(64,64)
    if u>.12: llamas(q,cx,cy+1,u,kf(u,(.12,.3),(.35,1.35,"f"),(1,.92)),1,kf(u,(.12,6),(.45,17)))
    o.sobre(q)
    if u<.36:
        r=kf(u,(0,7),(.14,15,"f"),(.36,5)); q=L(64,64)
        for y in range(64):
            for x in range(64):
                a=math.atan2(y-cy+7,x-cx); d=math.hypot(x-cx,(y-cy+7)*1.1); R=r*(1+.28*sin(a*8+1)) 
                if d<R: q.px(x,y,"l2" if d<R*.55 else "g2" if d<R*.8 else "g1")
        o.sobre(q)
    for i in range(10):  # trozos de papel y varillas
        a=-pi*(.08+.84*i/9); v=22+(i*7)%12; x=cx+cos(a)*v*u*1.25; y=cy-6+sin(a)*v*u*1.7+34*u*u
        if u>.06 and y<cy+3: o.lin(x,y,x+cos(u*9+i)*2.4,y+sin(u*9+i)*2.4,2 if i%3 and u<.6 else 1,"w2" if i%3==0 else "g1" if u<.5 else "g0")
    return o
def anillo(u):
    """Alcance del ritmo: borde fijo y onda que sale con cada golpe. 128x64."""
    o=L(128,64)
    for i in range(900):
        t=i*TAU/900; k=(i/900*24-u*2)%1
        o.px(R_(63.5+cos(t)*62),R_(31.5+sin(t)*30),"r3" if k<.18 else "r2")
        for m in(0,.5):
            v=(u+m)%1; r=.25+.72*(1-(1-v)**2)
            if (i//5)%(2 if v<.5 else 4)==0: o.px(R_(63.5+cos(t)*62*r),R_(31.5+sin(t)*30*r),"r2" if v<.4 else "r1")
    return o
def onda(u):
    """Onda de la campana con dos huecos para pasar. 256x128."""
    o=L(256,128); R=14+110*(1-(1-u)**1.5)
    for i in range(2400):
        t=i*TAU/2400
        if abs(sin(t-.35))<.3: continue
        for d,cc in((0,"r3" if u<.6 else "r2"),(-1,"r2"),(-3,"r1"),(-6,"r0")):
            if d<-2 and (i//14)%2: continue
            if u>.8 and (i//9)%3==0: continue
            o.px(R_(127.5+cos(t)*(R+d)),R_(63.5+sin(t)*(R+d)*.48),cc)
    return o
# nombre, cuadros, ms por cuadro, se repite
HOJAS={"danzante":(danzante,64,48,[("quieto",10,100,1),("andar",10,62,1),("reverencia",10,62,0),("giro",8,48,1),("freno",8,66,0),("mareo",12,80,1),("golpeado",6,55,0),("despertar",16,75,0),("despierto",10,100,1)]),
 "farolero":(farolero,64,48,[("quieto",10,105,1),("andar",10,70,1),("lanzar",18,58,0),("mareo",12,80,1),("golpeado",6,55,0),("despertar",16,75,0),("despierto",10,105,1)]),
 "tamborilera":(tamborilera,64,48,[("quieto",10,100,1),("andar",10,66,1),("tocar",14,52,1),("sin_ritmo",12,80,1),("golpeado",6,55,0),("despertar",16,75,0),("despierto",10,100,1)]),
 "pregonero":(pregonero,144,112,[("quieto",12,100,1),("andar",12,72,1),("campana",22,62,0),("preparar",8,70,0),("embestida",8,56,1),("freno",10,66,0),("mareo",12,90,1),("golpeado",6,55,0),("despertar",18,80,0),("despierto",12,100,1)])}
EFECTOS={"farolillo":(farolillo,12,40,1),"estela":(estela,8,45,0),"estallido":(estallido,12,50,0),"fuego":(fuego,12,65,1),"apagado":(apagado,10,65,0),"anillo_ritmo":(anillo,14,52,1),"onda":(onda,14,55,0)}
HOJAS={n:(comun(n,v[0]),*v[1:]) for n,v in HOJAS.items()}
fase=lambda f,n,b: f/n if b else f/(n-1)
def hoja(n):
    fn,w,h,ac=HOJAS[n]; im=Image.new("RGBA",(w*max(a[1] for a in ac),h*len(ac)))
    for r,(a,k,ms,b) in enumerate(ac):
        for f in range(k): im.paste(fn(a,fase(f,k,b)).img(),(f*w,r*h))
    return im
def tira(fn,n,ms,b):
    cs=[fn(fase(f,n,b)).img() for f in range(n)]; im=Image.new("RGBA",(cs[0].width*n,cs[0].height))
    for i,c in enumerate(cs): im.paste(c,(i*c.width,0))
    return im
if __name__=="__main__":
    import os,json,sys
    d="../enemigos"; os.makedirs(d,exist_ok=True); q=sys.argv[1:]
    for n in HOJAS:
        if not q or n in q: hoja(n).save(f"{d}/{n}.png",optimize=True)
    for n,e in EFECTOS.items():
        if not q or n in q: tira(*e).save(f"{d}/{n}.png",optimize=True)
    if q: sys.exit()
    TAM={"farolillo":([32,32],[16,16],"centro"),"estela":([16,16],[8,8],"centro"),"estallido":([64,64],[32,52],"suelo"),"fuego":([48,48],[24,40],"suelo"),"apagado":([48,48],[24,40],"suelo"),"anillo_ritmo":([128,64],[64,32],"centro del suelo"),"onda":([256,128],[128,64],"centro del suelo")}
    GOLPE={("farolero","lanzar"):{"aviso":[0,8],"golpe":[10],"salida":[22,-7]},("pregonero","campana"):{"aviso":[0,9],"golpe":[11]},("tamborilera","tocar"):{"golpe":[0,7]},("danzante","giro"):{"golpe":"todos"},("pregonero","embestida"):{"golpe":"todos"}}
    USO={"danzante":{"aviso":"reverencia","ataque":"giro","remate":"freno"},"farolero":{"aviso":"lanzar 0-8","ataque":"lanzar 9-17"},"tamborilera":{"ataque":"tocar","mareo":"sin_ritmo"},"pregonero":{"aviso campana":"campana 0-9","ataque campana":"campana 10-21","aviso embestida":"preparar","ataque embestida":"embestida","remate embestida":"freno"}}
    J={"personajes":{},"efectos":{}}; t=f"{d}/tiras"; os.makedirs(t,exist_ok=True)
    for n,(fn,w,h,ac) in HOJAS.items():
        im=Image.open(f"{d}/{n}.png"); an=[]
        for i,(a,k,ms,b) in enumerate(ac):
            im.crop((0,i*h,k*w,i*h+h)).save(f"{t}/{n}_{a}.png",optimize=True)
            an.append({"nombre":a,"archivo":f"tiras/{n}_{a}.png","fila":i,"cuadros":k,"ms":ms,"fps":round(1000/ms,1),"bucle":bool(b),**GOLPE.get((n,a),{})})
        J["personajes"][n]={"cuadro":[w,h],"pies":[32,45] if h==48 else [72,108],"uso":USO[n],"animaciones":an}
    for n,(fn,k,ms,b) in EFECTOS.items(): c,a,q_=TAM[n]; J["efectos"][n]={"archivo":f"{n}.png","cuadro":c,"apoyo":a,"apoyo_es":q_,"cuadros":k,"ms":ms,"fps":round(1000/ms,1),"bucle":bool(b)}
    json.dump(J,open(f"{d}/animaciones.json","w"),indent=1,ensure_ascii=False)
