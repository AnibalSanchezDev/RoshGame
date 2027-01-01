"""Enemigos de lado (mirando a la derecha) y de espaldas. Usan las mismas poses que la vista de frente."""
import math
from types import SimpleNamespace as NS
import enemigos as E
from enemigos import L,M,DC,R_,kf,ojos,farol,girado,campana,sin,cos,pi,TAU,P,rgb
from PIL import Image
pose=lambda n,a,u: NS(**getattr(E,"pose_"+n)(a,u))
def zancada(q,x,y,largo,p,amp,alza,ancho,cc,zap,anda,fase=0,y1=45):
    """Pierna de perfil: cc colores claro/oscuro, zap (suela, brillo, ancho, alto)."""
    px=sin(p+fase)*amp if anda else fase*1.2/pi; lv=max(0,cos(p+fase))*alza if anda else 0
    fx,fy=x+px,y1-zap[3]-lv
    q.lin(x,y,fx,fy,ancho,cc[0],None,cc[1]); q.r(R_(fx)-1,R_(fy),zap[2],zap[3],zap[0]); q.r(R_(fx)-1,R_(fy),zap[2]-2,1,zap[1])

# ---------- danzante
def danzante_e(acc,u):
    W,H=64,48; z=pose("danzante",acc,u); o=L(W,H); p=u*TAU; Y=14+z.cr; cx=32+z.sway
    q=L(W,H)
    for x,k in((28,R_(z.la)),(34,R_(z.lb))): q.r(x,39,2,5-k,"sk1"); q.r(x+1,39,1,5-k,"sk0"); q.r(x-(x<32),42-k,3,3,"g0")
    o.sobre(q.contorno()); q=L(W,H)
    for s in(0,1): # cintas: caen por detrás, a la vista
        sx=1 if s else -1; f=z.flare if acc!="reverencia" else z.flare*sx; c1,c0=(("a2","a1"),("l2","l1"))[s]
        for i in range(20):
            e=1-math.exp(-i/6); k=min(1,abs(f)/16); x=cx-.5+z.lean*.5+sx*(9+i*.12)+f*e+sin(p-i*.42+s*1.3)*(.4+i*.13)*z.am; yy=Y+16+i*(1-k*.75)
            if yy<45: q.r(R_(x)-1,R_(yy),2,2 if k>.25 else 1,c1 if i%6 else c0)
    o.sobre(q.contorno()); q=L(W,H); top=R_(Y+16); bot=min(41,R_(40+max(-1,z.cr*.35)))
    for y in range(top,bot+1):
        t=(y-top)/max(1,bot-top); w=R_(4+(z.falda-4)*t**.85); xc=R_(cx+z.lean*.5*(1-t)+(sin(p-t*1.5)*1.6*t if acc=="andar" else 0)+(z.flare*.18*t if acc=="freno" else 0))
        for i in range(-w,w):
            v=(i+w)/(2*w); pl=sin(v*11+1+sin(p)*.8); q.px(xc+i,y,"a2" if v<.25 and pl>-.3 else "a1" if pl>-.35 and v<.8 else "a0")
            if y==bot-1: q.px(xc+i,y,"g1" if v<.5 else "g0")
            if y==bot: q.px(xc+i,y,"l2" if (i+w)%4<2 else "l1")
    q.r(R_(cx+z.lean*.4)-2,top,4,2,"g1"); q.r(R_(cx+z.lean*.3)-2,top+2,1,4,"g0"); q.r(R_(cx+z.lean*.3)+1,top+2,1,5,"g0") # lazo del cinturón
    o.sobre(q.contorno()); tx=R_(cx-4+z.lean*.6); ty=R_(Y+12); q=L(W,H)
    for j,r in enumerate(["UTTTTll","UTSSTll",".USSsl.",".SSSss.","GGGGGgg"]): q.txt(tx,ty+j,[r],M)
    o.sobre(q.contorno()); q=L(W,H)
    if acc=="reverencia": a1=kf(u,(0,1.1),(.3,-.3),(.6,.5),(1,.1)); a2=kf(u,(0,1.1),(.3,-1.1),(.65,-.9),(1,.0))
    elif acc=="freno": a1=kf(u,(0,0),(.35,-.9,"f"),(.7,.9),(1,1.1)); a2=kf(u,(0,0),(.35,.3,"f"),(.7,.9),(1,1.1))
    else: a1=1.13+sin(p)*(.35 if acc=="andar" else .1); a2=1.13-sin(p)*(.35 if acc=="andar" else -.1)
    for sx,a,c in((-1,a1,("sk2","sk2","sk1")),(1,a2,("sk1","sk1","sk0"))):
        x0=tx+(0 if sx<0 else 6); x1=x0+sx*cos(a)*6.5; y1=ty+1+sin(a)*6.5; q.lin(x0-(sx<0),ty+1,x1-(sx<0),y1,2,*c); q.r(R_(x1)-1,R_(y1),3,1,"g1" if sx<0 else "g0")
    o.sobre(q.contorno()); q=L(W,H); q.txt(R_(cx-5.5+z.lean),R_(Y+(kf(u,(0,0),(.5,2.4),(.75,2.4),(1,0)) if acc=="reverencia" else 0)),DC["e"],M); o.sobre(q.contorno()); return o
def danzante_l(acc,u):
    W,H=64,48; z=pose("danzante",acc,u); o=L(W,H); p=u*TAU; Y=14+z.cr; an=acc=="andar"; cx=31+(1.5 if an else 0)
    inc=z.lean+(2 if an else 0)+(kf(u,(0,0),(.45,4,"f"),(.75,4),(1,-1,"a")) if acc=="reverencia" else 0)
    if acc=="reverencia": ab,al=kf(u,(0,1.5),(.4,2.6),(.75,2.9),(1,.3)),kf(u,(0,1.4),(.4,.5),(.75,.2),(1,2.8))
    elif acc=="freno": ab,al=kf(u,(0,.2),(.35,-.5,"f"),(1,1.5)),kf(u,(0,2.9),(.35,3.5,"f"),(1,1.4))
    elif an: ab,al=1.5+sin(p)*.75,1.5-sin(p)*.75
    else: ab,al=1.5+sin(p-.6)*.1,1.35-sin(p-.6)*.1
    hx,hy=cx+inc*.7,Y+13
    def mano(a): return hx+cos(a)*6.5,hy+sin(a)*6.5
    def brazo(a,c):
        q=L(W,H); x,y=mano(a); q.lin(hx-1,hy,x-1,y,2,*c); q.r(R_(x)-1,R_(y),3,2,"g1"); o.sobre(q.contorno())
    def cinta(a,s):
        q=L(W,H); x0,y0=mano(a); c1,c0=(("a2","a1"),("l2","l1"))[s]; f=(-9 if an else -2)+ (z.flare if acc=="freno" else 0)-(2 if acc=="reverencia" else 0)
        for i in range(20):
            e=1-math.exp(-i/7); k=min(1,abs(f)/13); x=x0+f*e*1.2+sin(p-i*.45+s*1.5)*(.4+i*.12); yy=y0+1+i*(1-k*.6)+cos(p-i*.4)*(i*.06 if an else 0)
            if yy<45: q.r(R_(x),R_(yy),2,2,c1 if i%6 else c0)
        o.sobre(q.contorno())
    cinta(al,1); brazo(al,("sk1","sk1","sk0")); q=L(W,H)
    for fs,c in((pi,("sk0","sk0")),(0,("sk1","sk0"))): zancada(q,cx-1,37,6,p,4.5,3,2,c,("g0","g1" if fs==0 else "g0",4,2),an,fs)
    o.sobre(q.contorno()); q=L(W,H); top=R_(Y+16); bot=min(41,R_(40+max(-1,z.cr*.35)))
    for y in range(top,bot+1):
        t=(y-top)/max(1,bot-top); w=R_(3.3+(z.falda*.86-3.3)*t**.85); xc=R_(cx+inc*.5*(1-t)+(-1.8*t+sin(2*p-t*1.5)*1.1*t if an else 0)+(z.flare*.2*t if acc=="freno" else 0))
        for i in range(-w,w):
            v=(i+w)/(2*w); pl=sin(v*8+2.5+sin(p)*.8); q.px(xc+i,y,"a2" if v<.3 and pl>-.3 else "a1" if pl>-.45 and v<.85 else "a0")
            if y==bot-1: q.px(xc+i,y,"g1" if v<.5 else "g0")
            if y==bot: q.px(xc+i,y,"l2" if (i+w)%4<2 else "l1")
    o.sobre(q.contorno()); tx=R_(hx-3); ty=R_(Y+12); q=L(W,H)
    for j,r in enumerate(["UUTTl.","UUTTTl",".UUTTl",".SSSs.","GYGGg."]): q.txt(tx-(1 if inc>3 and j>2 else 0),ty+j,[r],M)
    o.sobre(q.contorno()); cinta(ab,0); brazo(ab,("sk2","sk2","sk1")); q=L(W,H)
    x0=R_(cx-5.5+inc+.5); y0=R_(Y+(kf(u,(0,0),(.5,2.4),(.75,2.4),(1,0)) if acc=="reverencia" else 0)); q.txt(x0,y0,DC["l"],M); q.contorno(); ojos(q,x0+8,y0+7,0,False,acc=="reverencia" and .2<u<.8); o.sobre(q); return o

# ---------- farolero
def farolero_v(acc,u,lado):
    W,H=64,48; z=pose("farolero",acc,u); o=L(W,H); p=u*TAU; an=acc=="andar"; lanz=z.lanz; y=12+z.cr; ln=z.lean+(1.5 if an and lado else 0); ang=z.ang; K=z.K
    q=L(W,H)
    if lado:
        for fs,c in((pi,("s0","s0")),(0,("s1","s0"))): zancada(q,31,33,8,p,5,3.4,2,c,("w1","w2",5,3),an,fs)
        if lanz and z.lean>2: q.r(36,42,4,3,"w1")
    else:
        for x,k in((29,R_(z.la)),(33,R_(z.lb))): q.r(x,34,2,9-k,"s1"); q.r(x+1,34,1,9-k,"s0"); q.r(x-1,41-k,3,4,"w1")
    o.sobre(q.contorno())
    sx=32+ln*.7; hx,hy=sx+5,y+12.5+z.hyp; pt=lambda d,a=None:(hx+cos(ang if a is None else a)*d,hy+sin(ang if a is None else a)*d)
    atras=-25 if not lanz else kf(u,(0,-25),(.25,-14),(.75,-14),(1,-25)); va=z.va
    if lado: # brazo lejano, sujeta la pértiga por detrás
        q=L(W,H); m=pt(-7); q.lin(sx-1,y+13,m[0],m[1]+1,2,"m1"); o.sobre(q.contorno())
    q=L(W,H); y0=R_(y+11); n=42-y0-2
    for j in range(n):
        t=j/n; ext=int(max(0,t-.5)*5); cola=(-va*2.2*max(0,t-.5) + (sin(2*p-1.2)*1.2-2)*max(0,t-.4)*1.4*(an and lado) + (sin(p-1.2-t)*1.6*max(0,t-.4) if an and not lado else 0)); dx=R_(ln*(1-t)*.7+cola)
        a,b=((-3-ext,2+ext//2) if lado else (-4-ext,4+ext))
        for i in range(a,b+1): q.px(32+dx+i,y0+j,"m3" if i==a and t<.8 else "m2" if i<(0 if lado else 1) else "m1")
        if lado and j in(2,5): q.px(34+dx,y0+j,"g1")
        if not lado:
            if t>.35: q.px(32+dx,y0+j,"m0")
            if j in(9,): q.px(30+dx,y0+j,"g1"); q.px(34+dx,y0+j,"g0")
        if j==8: q.r(32+dx+a,y0+j,b-a+1,1,"w1")
        if j==0: q.r(32+dx+a+1,y0,b-a-1,1,"l1" if lado else "m3")
    o.sobre(q.contorno()); (x0,yy0),(x1,yy1)=pt(atras),pt(19)
    if lanz and .48<u<.68:
        q=L(W,H); a0=K(u-.09)
        for i in range(60):
            a=a0+(ang-a0)*i/59
            for d in range(15,21):
                if i/59>(.15+(20-d)*.1): q.px(*map(R_,pt(d,a)),"g2" if i>44 else "g1" if i>24 else "g0")
        o.sobre(q)
    q=L(W,H); q.lin(x0,yy0,x1,yy1,2,"w3","w4","w2"); o.sobre(q.contorno()); suelto=lanz and .54<u<.9
    for i,d in enumerate([atras+2,atras+10,9,18]):
        if suelto and i==3: continue
        x,yy=pt(d); e=.66*(u-.9)/.1+.1 if lanz and u>=.9 and i==3 else .66; farol(o,min(W-5,max(4,x)),yy+1,va+sin(p+i)*.07,e,.5*sin(p*2+i*2))
    q=L(W,H)
    if not lado:
        if lanz: m=pt(-8); q.lin(sx-6,y+13,m[0],m[1],2,"m2","m3","m2"); q.r(R_(m[0])-1,R_(m[1]),3,2,"sk1")
        else: k=sin(p)*(2 if an else .5); q.lin(sx-6,y+12,sx-7-k*.5,y+18+k*.5,2,"m2","m3","m2"); q.r(R_(sx-7-k*.5),R_(y+19+k*.5),2,2,"sk1")
        q.lin(sx+4,y+13,hx,hy+1,2,"m1","m2","m0")
    else: q.lin(sx-1,y+13,hx-1,hy+1,3,"m2","m3","m1")
    q.r(R_(hx)-1,R_(hy)-1,3,3,"sk1"); q.px(R_(hx)-1,R_(hy)-1,"sk2"); o.sobre(q.contorno())
    q=L(W,H); X=R_(28+ln)+(1 if lado else 0); Yh=R_(y+(.5-.5*cos(p-.8) if not lanz and not an else 0))
    F=["..wWVV...","..WVVV...","..WVVVw..","..gGGgg..","wWVVVVVWw"]+([".oooLLLL.",".oooLLLL.",".oSLLLLLS","..sLLLL..","..sSLLL..","...sSS..."] if lado else [".oOooooq.",".oooooqq.",".ooooooq.","..ooooq..","..SSSss..","...SSs..."])
    for j,f in enumerate(F): q.txt(X+(R_(-va*1.6) if j<2 else 0),Yh+j,[f],M)
    q.contorno()
    if lado: ojos(q,X+6,Yh+6,0,False,lanz and .05<u<.14); q.r(X+5,Yh+9,3,1,"s1")
    if lado and lanz and .5<u<.7: q.r(X+6,Yh+10,1,1,"k")
    o.sobre(q); return o

# ---------- tamborilera
def tambor(o,cT,ty,wb,g,gx):
    q=L(o.w,o.h); H=45-ty-3; cT=R_(cT)
    for j in range(H):
        w=wb if 2<j<H-2 else wb-1
        for i in range(-w,w): v=(i+w)/(2*w); q.px(cT+i,ty+3+j+R_(2.4*math.sqrt(max(0,1-(i/w)**2))),"w3" if v<.25 else "w2" if v<.72 else "w1")
    for i in range(-wb+1,wb-1):
        arc=R_(2.4*math.sqrt(max(0,1-(i/wb)**2))); zz=abs((i+12)%8-4); q.px(cT+i,ty+5+arc+zz,"g1" if i<2 else "g0"); q.px(cT+i,ty+4+arc,"a1" if i<3 else "a0"); q.px(cT+i,ty+H+1+arc,"a1" if i<3 else "a0")
    q.elipse(cT-.5,ty+2.5,wb,3.6,"a1"); q.elipse(cT-.5,ty+2,wb-1.4,2.8,"l2"); q.elipse(cT+1,ty+2.6,wb-3.5,2,"l1")
    if g>0: q.elipse(cT-.5+gx,ty+2,1.5+(1-g)*4,.8+(1-g)*1.2,"l0")
    o.sobre(q.contorno())
def tamborilera_v(acc,u,lado):
    W,H=64,48; z=pose("tamborilera",acc,u); o=L(W,H); p=u*TAU; an=acc=="andar"; toca=acc=="tocar"; y=18+z.cr; g=max(z.gi,z.gd); ty=R_(32+g*1.8) if toca else R_(y+14)
    if lado: cx=25+z.sway*.35+(1 if an else 0); cT=40+(sin(2*p)*.6 if an else 0); wb=11+(g>.35); gx=-2.5 if z.gi>z.gd else 2.5
    else: cx=32+z.sway; cT=32+(z.sway*.5 if not toca else 0); wb=13+(g>.35); gx=-4.5 if z.gi>z.gd else 4.5
    def brazos(cual,atras=False):
        q=L(W,H)
        for s,a in((-1,z.ai),(1,z.ad)):
            if s not in cual: continue
            if lado:
                sx,sy=cx+2,y+13
                mx,my=(cT-4+s*-1.5+a*-1,ty+0-a*9) if toca else (cT-7,ty+1+s*.5); an_=kf(a,(0,.1),(1.12,-1.35)) if toca else .05; bx,by=mx+cos(an_)*7,my+sin(an_)*7
                c="l1" if s<0 else "l0"
            else:
                sx,sy=cx+s*6,y+13; mx,my=(cT+s*(12+a*1.5),ty+1-a*9) if toca else (32+s*12+z.sway*.6,y+15); an_=kf(a,(0,.12),(1.12,-1.5)) if toca else .05; bx,by=mx-s*cos(an_)*8,my+sin(an_)*8; c="l1" if s<0 else "l0"
            q.lin(mx,my,bx,by,1,"w4"); q.r(R_(bx)-1,R_(by)-1,3,2,"l2"); q.lin(sx-(s<0),sy,mx,my,2,c); q.r(R_(mx)-1,R_(my)-1,3,3,"sk2" if s<0 else "sk1")
        o.sobre(q.contorno())
    def golpe():
        if toca and g>.3:
            for k in range(5):
                a=-pi/2+(k-2)*.55; d=3+(1-g)*9; o.r(R_(cT+gx+cos(a)*d*1.2),R_(ty+1+sin(a)*d*.7),1,1 if k%2 else 2,"r3" if g>.6 else "r2")
    if not lado: tambor(o,cT,ty,wb,g,gx); brazos((-1,1)); golpe()
    q=L(W,H)
    if lado:
        for fs,c in((pi,("h0","h0")),(0,("h1","h0"))): zancada(q,cx-1,37,7,p,4,3,3,c,("w1","w2",5,3),an,fs)
    else:
        for x,k in((27,R_(z.la)),(34,R_(z.lb))): q.r(x,38,3,6-k,"h1"); q.r(x-(x<32),42-k,4,3,"w1")
    o.sobre(q.contorno()); q=L(W,H)
    for j in range(12 if lado else 13):
        w=(4 if lado else 5)+j//3
        for i in range(-w,w+1): q.px(R_(cx-(j*.12*(an and lado)))+i,R_(y)+12+j,"l2" if i==-w else "l1" if i<(-1 if lado else 1) else "l0")
    if not lado: # correa del tambor en aspa
        for j in range(10): q.r(R_(cx)-5+j,R_(y)+12+j,2,1,"w2"); q.r(R_(cx)+4-j,R_(y)+12+j,2,1,"w1")
    o.sobre(q.contorno())
    if lado: brazos((1,)); tambor(o,cT,ty,wb,g,gx); golpe()
    lag=sin(p-1.1)*1.4 if not toca else g*1.8-.9; hx=R_(cx-7+z.sway*.3); hy=R_(y+(.5-.5*cos(p-.8) if not toca else 0)); q=L(W,H)
    for s in((-1,1) if not lado else (-1,)):
        mx,my=(hx+6.5+s*8,hy+1.5-lag*.6) if not lado else (hx+2-(1 if an else 0),hy+1-lag*.6); q.elipse(mx,my,3.3 if lado else 3,3.3 if lado else 3,"g0"); q.elipse(mx-.5,my-.5,1.7,1.7,"g1")
    o.sobre(q.contorno()); q=L(W,H); C={"J":"g1","H":"g0","h":"h1","L":"sk2","S":"sk1","s":"sk0"}
    q.txt(hx,hy,["....JJHHH....","..JJJHHHHHH..",".JJJHHHHHHHH.",".JJHHHHHHHHH.","JJHHHHHHHHHHH","JHHHHHHHHHLLL","HHHHHHhHLLLLL","hHHHHhSLLLLLL","hhHHHhSLLLLLL",".hhHhhSLLLLLs","..hhhsSLLLL..","....ssSSSS..."] if lado else
      ["....JJhHH....","..JJJHhHHHH..",".JJJHHhHHHHh.",".JJHHHhHHHHh.","JJHHHHhHHHHHh","JHHHHHhHHHHHh","HHHHHHhHHHHhh","HHHHHhhhHHHhh","HHHHhhhhhHHhh",".HHhhhhhhhhh.","..hhhSSSshh..","....SSSss...."],C); q.contorno()
    if lado: ojos(q,hx+10,hy+6,0,False); (q.r(hx+10,hy+10,2,1,"h0") if toca else None); q.px(hx+8,hy+9,"sk0")
    o.sobre(q)
    if lado: brazos((-1,))
    return o

# ---------- pregonero
def pregonero_v(acc,u,lado):
    W,H=144,112; z=pose("pregonero",acc,u); o=L(W,H); c=72; p=u*TAU; an=acc=="andar"; cam=acc=="campana"; emb=acc=="embestida"; pre=acc=="preparar"; fre=acc=="freno"
    lean,sway,brazo,th,bad,grito,panza=z.lean*(1.25 if lado else 1),z.sway*(.3 if lado else 1),z.brazo,z.th,z.bad,z.grito,z.panza; y=49+z.cr; A=z.A
    L_=lambda f: lean*f+sway
    vuela=(18 if emb else kf(u,(0,18),(.5,0)) if fre else 5 if an and lado else 0)
    hx=(c-17 if lado else 49)+L_(.8)-(5 if emb else 0); hy=y+30-(7 if emb else 0)
    def pergamino():
        q=L(W,H); cola=18-R_(8*emb); pts=[]
        for i in range(58):
            yy=hy+1+i*(.72 if vuela>9 else 1)
            if yy>103: break
            pts.append((hx-4-sin(i*.16+p)*1.5-i*.1-vuela*(1-math.exp(-i/22))*1.3-L_(.2),yy))
        for x,yy in pts: x=R_(x); w=7 if lado else 10; q.r(x-4,R_(yy),w,2,"l1"); q.r(x-4,R_(yy),2,2,"l2"); q.r(x-5+w,R_(yy),1,2,"l0")
        ex=pts[-1][0]
        for i in range(cola): yy=104+R_(sin(i*.5+p)); q.r(R_(ex)-4-i,yy,9 if i==0 else 1,3,"l1"); q.px(R_(ex)-4-i,yy,"l2")
        q.elipse(R_(ex)-cola-4,104,3,3,"l1"); q.elipse(R_(ex)-cola-4,104,1.4,1.4,"l0"); q.r(hx-8,hy-1,10 if lado else 13,3,"g0"); q.r(hx-8,hy-1,10 if lado else 13,1,"g1"); o.sobre(q.contorno())
    def manga(x0,y0,x1,y1,claro):
        q=L(W,H); q.lin(x0,y0,x1,y1,8,"h1","h2" if claro else None,"h0"); o.sobre(q.contorno()); q=L(W,H); X,Y=R_(x1),R_(y1)
        q.r(X-1,Y-1,10,4,"g0"); q.r(X-1,Y-1,6,1,"g1"); q.r(X,Y+3,8,6,"l2" if claro else "l1"); q.r(X+6,Y+3,2,6,"l0"); o.sobre(q.contorno())
    hom=R_(L_(1))
    if lado: manga(c-11+hom,y+18,hx-3,hy-9,False)
    pergamino(); q=L(W,H)
    def bota(x,y0,k,cl):
        x=R_(x); k=R_(k); q.r(x,y0,9,13-k,"l1" if cl else "l0"); q.r(x,y0,3,13-k,"l2" if cl else "l1"); q.r(x-1,98-k,11,10,"w1")
        if cl: q.r(x-1,98-k,4,9,"w2")
        q.r(x-1,105-k,16 if lado else 12,3,"w1"); q.r(x-1,105-k,8 if lado else 6,1,"w2"); q.r(x+(3 if lado else 1),101-k,5,2,"g1") if lado else q.r(x+3,92,1,6,"l0")
    if lado:
        mv=an or emb; amp=9 if an else 13
        for fs in(pi,0): bota(c-4+(sin(p+fs)*amp if mv else -4*(fs>0)+2),88,max(0,cos(p+fs))*(5 if an else 9) if mv else (z.la if pre and fs==0 else 0),fs==0)
    else:
        for x,k in((60,z.la),(75,z.lb)): bota(x+R_(sway*.3),88,k,True)
    o.sobre(q.contorno()); q=L(W,H); y0=R_(y+13); n=max(30,97-y0)
    for j in range(n):
        t=j/n; yy=y0+j; fal=((-3+sin(2*p-1.6)*1.6)*max(0,t-.55)/.45 if (an or emb) and lado else sin(p-1.6)*2.2*max(0,t-.55)/.45 if an or emb else -lean*.25*max(0,t-.6)/.4); x=R_(c+L_(1-t)+fal)
        if lado:
            b=R_(10+4*sin(min(1,t*1.4)*pi/2)+(5*(t-.72)/.28 if t>.72 else 0)); f=R_(8+(13+panza)*sin(min(1,t*1.45)*pi/2)**1.2 if t<.74 else 21-9*(t-.74)/.26)
            for i in range(-b,f): v=(i+b)/(b+f); q.px(x+i,yy,"h2" if v<.13 else "h1" if v<.66 else "h0")
            ch=min(9,2+j//3) if t<.66 else max(0,9-R_((t-.66)*n)) # chaleco asomando por delante
            for i in range(f-ch,f): q.px(x+i,yy,"a2" if i<f-ch+2 and t<.6 else "a1" if i<f-3 else "a0")
            if ch: q.r(x+f-ch-2,yy,2,1,"g1")
            if 5<=j<26 and j%5<2 and ch>4: q.r(x+f-3,yy,2,1,"g2" if j%5==0 else "g1")
            if t>.7: q.px(x-b+9,yy,"h0")
            if j==R_(n*.76): q.r(x-4,yy,8,1,"g1")
        else:
            w=12+(10+panza)*sin(min(1,t*1.55)*pi/2) if t<.72 else 22+panza+3*(t-.72)/.28; w=R_(w)
            for i in range(-w,w): v=(i+w)/(2*w); q.px(x+i,yy,"h2" if v<.13 else "h1" if v<.72 else "h0")
            if t>.6: q.r(x-1,yy,2,1,"h0"); q.px(x-2,yy,"h2")
            if j<28: bb=R_(j*1.05); q.r(x+10-bb,yy,4,2,"g1" if j>12 else "g0") # banda, al revés que por delante
            if j==R_(n*.6): q.r(x-8,yy,16,3,"h0"); q.r(x-7,yy,2,2,"g1"); q.r(x+5,yy,2,2,"g0")
    o.sobre(q.contorno())
    if not lado: manga(c-23+hom,y+17,hx-4,hy-9,True)
    def charretera(x):
        q=L(W,H); Y=R_(y); fl=R_(sin(p-1.2)*.8 if an or emb else 0); q.elipse(x+5.5,Y+16,7.5,3.6,"g0"); q.elipse(x+4.5,Y+15.3,5.5,2.4,"g1"); q.r(x+2,Y+14,4,1,"g2")
        for i in range(0,14,2): q.r(x-1+i+fl,Y+19,1,3,"g1" if i<7 else "g0")
        o.sobre(q.contorno())
    if not lado: charretera(c-23+hom); charretera(c+11+hom)
    C=R_(c+(1 if lado else 0)+L_(1.25)); hyc=R_(y-3+(.7-.7*cos(p-.9) if acc=="quieto" else 0)+(3 if emb else kf(u,(0,0),(1,3)) if pre else 0)); q=L(W,H)
    if lado:
        q.elipse(C,hyc+10,10.5,9.5,"sk1"); q.elipse(C+2,hyc+9,8,8,"sk2"); q.r(C+10,hyc+8,4,4,"sk1"); q.r(C+10,hyc+8,3,2,"sk2"); q.r(C+10,hyc+11,3,1,"sk0")
        for j in range(12): q.r(C-11+max(0,(j-8)),hyc+3+j,R_(7-(j>8)),1,"s2" if j%4==1 else "s1")
        q.contorno(); q2=L(W,H); gr=R_(grito*2)
        for j in range(13+gr):
            a=[-4,-4,-4,-4,-4,-3,-2,0,1,3,5,7,8][max(0,j-gr) if j>4 else j]; b=[-1,-1,1,10,11,12,12,13,13,13,12,11,10][max(0,j-gr) if j>4 else j]; bx=R_((-1.5+sin(2*p-1)*1 if an or emb else -lean*.15)*j/13)
            for i in range(a,b): q2.px(C+bx+i,hyc+8+j,"l0" if i<a+2 or (i+j*2)%7==0 else "s2" if i<b-3 else "s1")
        q2.contorno(); q.sobre(q2); ojos(q,C+7,hyc+6,0,False,pre and u<.2,3); q.r(C+5,hyc+4,5,2,"s1"); q.r(C-2,hyc+8,3,4,"sk1"); q.px(C-1,hyc+9,"sk0")
        for i in range(8): q.r(C+12-i,hyc+12+(0 if i<5 else -(i-4)//2)-(R_(grito*1.4) if i>2 else 0),1,3 if i<5 else 2,"l2" if i>3 else "l1")
        if grito>.3: q.r(C+7,hyc+15,6,1+R_(grito*4),"k"); q.r(C+8,hyc+18,3,1,"sk0")
        else: q.r(C+8,hyc+15,4,1,"k")
    else:
        q.elipse(C-.5,hyc+10,11,9.5,"s1"); q.r(C-12,hyc+8,2,4,"sk1"); q.r(C+10,hyc+8,2,4,"sk0")
        for i in range(-9,10,3): q.lin(C+i,hyc+4,C+i*.8,hyc+17,1,"s2" if i<1 else "s0")
        q.r(C-8,hyc+18,16,2,"sk1"); q.contorno(); q2=L(W,H); cl=R_(sin(p-1.4)*1.5 if an or emb else -lean*.2) # coleta con lazo
        for j in range(9): q2.r(C-2+R_(cl*j/9),hyc+17+j,5-(j>5)*2,1,"s2" if j%3 else "s1")
        q2.r(C-4,hyc+16,9,3,"a1"); q2.r(C-4,hyc+16,3,1,"a2"); q.sobre(q2.contorno())
    o.sobre(q); q=L(W,H); salto=R_(max(0,-z.cr)*.35+(kf(u,(.46,0),(.52,3),(.62,0)) if cam else 0)); t=hyc-9-salto; C2=C-R_(lean*.08)
    for j in range(13):
        if lado: a=[4,6,8,9,10,11,12,13,14,15,16,14,11][j]; b=[4,6,8,9,10,12,13,15,17,19,20,17,12][j]
        else: a=b=[5,8,10,12,13,15,16,18,19,20,20,18,13][j]
        for i in range(-a,b): q.px(C2+i,t+j,"m2" if i<-a*.35 and j>1 else "m1" if i<b*.5 else "m0")
        q.px(C2-a,t+j,"g1"); q.px(C2+b-1,t+j,"g0")
    q.r(C2-12,t+12,25,1,"g0")
    if lado: q.elipse(C2+5.5,t+6,2.4,3,"g1"); q.elipse(C2+5,t+5.5,1.2,1.4,"g2")
    q.contorno(); q2=L(W,H); vx=-lean*.5-((3+sin(2*p-1.3)*2) if (an or emb) and lado else sin(p-1.3)*2.5 if an or emb else 0); d=-1 if lado else 1
    for i in range(14): k=i/13; q2.elipse(C2+(0 if lado else 2)+d*i*.9+vx*k*k,t-1-sin(i*.25)*7+sin(p-k*3)*1.6*k-vx*.15*k,2.3-k,2,"a2" if i%3 else "l2")
    q.sobre(q2.contorno()); o.sobre(q)
    sx,sy=c+(1 if lado else 14)+hom,y+18; rr=z.rr+(5 if lado else 0); X=sx+cos(brazo)*rr*(1.1 if lado else .9)+2; Y=sy+sin(brazo)*rr*(1 if brazo>0 else 1.25)-4; manga(sx,sy,X,Y,lado)
    if lado: charretera(c-4+hom)
    bx,by=X+4,(Y+6 if brazo<-.3 else Y+9.5)
    if cam and .4<u<.58:
        q=L(W,H)
        for i in range(70):
            a=A(u-.1)+(brazo-A(u-.1))*i/69
            for dd in range(24,34):
                if i/69>.1+(33-dd)*.07: q.px(sx-1+(4 if lado else 0)+cos(a)*dd,sy+4+sin(a)*dd,"g2" if i>55 else "g1" if i>30 else "g0")
        o.sobre(q)
    q=L(W,H); girado(q,bx+sin(th+bad)*-13.5,by+cos(th+bad*.5)*14,0,lambda a,v:"w2" if a*a+v*v<5.5 else None,4); girado(q,bx,by,th,campana,21); o.sobre(q.contorno())
    q=L(W,H); q.r(R_(X)+1,R_(Y)+4,6,4,"l1"); q.r(R_(X)+1,R_(Y)+4,6,1,"l2"); o.sobre(q)
    if cam and .48<u<.75:
        k=(u-.48)/.27
        for s in(-1,1):
            for m in(0,1):
                r=13+k*9+m*4
                for i in range(-9,10): a=i*.07; o.px(R_(bx-sin(th)*9+s*cos(a)*r),R_(by+9+sin(a)*r),"r3" if m==0 and k<.5 else "r2" if m==0 else "r1")
    return o
VISTA={"danzante":(danzante_l,danzante_e),"farolero":tuple(lambda a,u,l=l:farolero_v(a,u,l) for l in(1,0)),"tamborilera":tuple(lambda a,u,l=l:tamborilera_v(a,u,l) for l in(1,0)),"pregonero":tuple(lambda a,u,l=l:pregonero_v(a,u,l) for l in(1,0))}
SOLO_FRENTE={"giro","mareo","sin_ritmo","despertar","despierto"}
def cuadro(n,vista,acc,u):
    fn=VISTA[n][vista=="espaldas"]
    if acc!="golpeado": return fn(acc,u)
    o=fn("quieto",.5); G=2.2 if n=="pregonero" else 1; s=-1 if vista=="lado" else 1
    dx=R_(s*kf(u,(0,0),(.25,4,"f"),(.6,2),(1,0))*G**.5); m=o.a[...,3]>0
    if u<.4: o.a[m]=(*rgb(P["l2" if u<.15 else "sk2"]),255)
    r=L(o.w,o.h); r.pega(o,dx,0); return r
def tiras(n):
    """Exporta las tiras de un personaje y una hoja de repaso."""
    fn,w,h,ac=E.HOJAS[n]; filas=[]
    for v in("lado","espaldas"):
        for a,k,ms,b in ac:
            if a in SOLO_FRENTE: continue
            im=Image.new("RGBA",(k*w,h))
            for f in range(k): im.paste(cuadro(n,v,a,E.fase(f,k,b)).img(),(f*w,0))
            im.save(f"../enemigos/tiras/{n}_{a}_{v}.png",optimize=True); filas.append(im)
    r=Image.new("RGBA",(max(i.width for i in filas),h*len(filas)),"#2c3458")
    for j,i in enumerate(filas): r.alpha_composite(i,(0,j*h))
    r.convert("RGB").save(f"/tmp/vistas_{n}.png")
if __name__=="__main__":
    import sys
    for n in sys.argv[1:] or VISTA: tiras(n)
