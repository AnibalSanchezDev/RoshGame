"""Etilio y Posfacio como clientes de la taberna. Cuadros de 112x112, apoyo en el suelo en (56,108)."""
import math,os,sys,json
from enemigos import L,R_,kf,girado,sin,cos,pi,TAU,P,rgb,fase,papel
from PIL import Image
W=H=112
class D(L):
    """Lienzo con margen de 8 px a los lados y 16 arriba, para el disco, la corona y los efectos."""
    def px(s,x,y,c): super().px(x+8,y+16,c)
    def r(s,x,y,w,h,c): super().r(x+8,y+16,w,h,c)
VOZ={"etilio":(0,1,2,1,0,1,2,2,1,0,1,1,0,0,0,0),"posfacio":(0,2,3,1,0,2,3,3,1,2,0,1,3,2,1,0)}
def voz(n,u): return VOZ[n][int(u*16+.01)%16] # cuánto se abre la boca en cada cuadro de «hablar»
def nuevo(): return D(W,H)
def chispa(o,x,y,t):
    x,y=R_(x),R_(y); c="l2" if t<.35 else "g2" if t<.7 else "g1"; o.px(x,y,c)
    if t<.55: [o.px(x+a,y+b,"g2") for a,b in((1,0),(-1,0),(0,1),(0,-1))]
def jarra(q,x,y,th,llena=False):
    """Jarra de barro de Etilio, enganchada por la base."""
    def f(a,v):
        v=-v
        if 0<=v<12:
            w=[3,4,5,5.5,5.5,5,4.2,3.2,2.6,2.6,3.6,4][int(v)]
            if abs(a)<=w:
                if int(v)==11: return "h0" if abs(a)<w-1 else "g1"
                if int(v) in(4,5) : return "h2" if a<w*.3 else "h1"
                return "g2" if -w*.8<a<-w*.45 else "g1" if a<w*.1 else "g0"
            if 3<v<10 and w<a<w+2.6 and not(5<v<8 and a<w+1.2): return "g0"
        return None
    girado(q,x,y,th,f,15)
def etilio(acc,u):
    o=nuevo(); p=u*TAU; el=acc=="elegido"; be=acc=="beber"; ha=voz("etilio",u) if acc=="hablar" else 0
    # pose: todo pesa, menos cuando lo eligen
    res=.5-.5*cos(p); luz=0; cab=res*1.6; ergo=0; inc=0; copa=0; ojo=0
    if acc=="hablar": cab=res*1.2+ha*.5; inc=1.2*sin(p); copa=.1+.09*sin(p*2)
    if be: copa=kf(u,(0,0),(.12,-.12),(.3,1,"f"),(.52,1.06),(.64,.55),(.8,.5),(1,0)); cab=kf(u,(0,0),(.3,-1.5),(.52,-2),(.66,2),(.84,3.5,"f"),(1,0)); inc=kf(u,(0,0),(.3,-2),(.52,-3),(.66,1),(.84,1),(1,0)); res=0
    if el: luz=kf(u,(.12,0),(.34,1,"f"),(.8,1),(1,0)); ergo=kf(u,(0,0),(.1,-1),(.34,6,"f"),(.8,5),(1,0)); cab=0; res=0
    yh=17+cab-ergo; yt=40+res*1-ergo*.7; cx=44+inc*.4
    # disco roto sobre la cabeza
    q=nuevo(); dx,dy=cx+inc,yh-15-(ergo*.3)+sin(p)*.8*(not el)
    for i in range(300):
        a=i*TAU/300
        roto=(.5<a<1.15 or 2.5<a<2.9 or 5.3<a<5.5) and luz<.5
        if roto: continue
        for r in range(7,10): q.px(R_(dx+cos(a)*r),R_(dy+sin(a)*r),("g2" if r<9 else "g1") if luz>.5 else ("s2" if a>3.3 and a<5 else "s1"))
    if luz>.5: q.elipse(dx,dy,5.4,5.4,"g1"); q.elipse(dx-.5,dy-.5,3.6,3.6,"g2"); q.elipse(dx-.5,dy-.5,1.8,1.8,"l2")
    else: q.r(dx+4,dy+4,3,2,"s1"); q.r(dx+9,dy+2+sin(p)*1,2,2,"s2")
    o.sobre(q.contorno())
    # taburete, piernas y túnica bajo la mesa
    q=nuevo(); q.r(28,70,34,16,"h1"); q.r(28,70,7,16,"h2"); q.r(52,70,10,16,"h0")
    for x in(35,42,49): q.r(x,72,1,14,"h0")
    q.r(28,84,34,2,"g0"); o.sobre(q.contorno()); q=nuevo()
    for x in(31,49): q.r(x,86,7,4,"sk1"); q.r(x,86,3,2,"sk2"); q.r(x-1,89,9,2,"g0"); q.r(x+2,86,2,4,"g0")
    o.sobre(q.contorno())
    # torso huesudo con manto caído
    q=nuevo(); hom=yt
    for j in range(34):
        t=j/33; w=14-3*t+2*(t>.7); x=cx-.5+inc*.3*(1-t)
        w=min(w,6+j*2.2)
        for i in range(-R_(w),R_(w)+1): q.px(x+i,hom+j,"sk2" if i<-w*.55 else "sk1" if i<w*.45 else "sk0")
    for j in(13,17,21): q.r(cx-8+(j-13)*.2,hom+j,5,1,"sk0"); q.r(cx+2,hom+j,5,1,"sk0")
    q.r(cx-1,hom+11,1,13,"sk0")
    for j in range(36): # manto de vino sobre un hombro
        a=R_(cx+3+j*-.33); q.r(a,hom+max(0,2-j)+j,R_(13+j*.42),1,"h1"); q.r(a,hom+j,2,1,"g0" if luz<.5 else "g1"); q.r(a+2,hom+j,3,1,"h2"); q.r(a+R_(11+j*.4),hom+j,3,1,"h0")
        if j%7<5: q.px(a+8,hom+j,"h0")
    # collar ancho, le faltan piezas
    for k,(rw,rh,c1,c2) in enumerate(((13,10,"g0","g1"),(11.5,8.5,"a0","a1"),(10,7,"g0","g1"),(8,5.3,"h1","h2"),(6.5,4,"g0","g1"))):
        for y in range(0,int(rh)+1):
            for x in range(-int(rw),int(rw)+1):
                if (x/rw)**2+(y/rh)**2<=1:
                    if k<2 and luz<.5 and (5<x<8 or -9<x<-7) : continue
                    q.px(cx+x,hom+y,c2 if x<2 or luz>.5 else c1)
    o.sobre(q.contorno())
    # cabeza: tocado a rayas, cara consumida
    hx=cx+inc; q=nuevo()
    for j in range(27):
        w=8+min(j,6)*.75 if j<7 else 12.5+(j-7)*.16; x=hx-.5
        for i in range(-R_(w),R_(w)+1):
            ray=(j+abs(i)//3)%4<2; q.px(x+i,yh-4+j,("g1" if ray else "h1") if luz>.5 else ("h2" if i<w*.3 else "h1") if ray else ("l0" if i<w*.1 else "s1"))
    q.contorno(); q.r(hx-9,yh+1,18,2,"g0" if luz<.5 else "g1"); q.r(hx-9,yh+1,7,1,"g1" if luz<.5 else "g2")
    # racimo marchito en la frente
    for a,b in((-2,0),(0,-1),(1,0),(-1,2),(0,1),(0,3)): q.r(hx+a,yh-1+b,2,2,"h0"); q.px(hx+a,yh-1+b,"h2" if luz<.5 else "l2")
    q.r(hx-5,yh-1,3,1,"a0"); q.r(hx+3,yh-1,3,1,"a0"); o.sobre(q); q=nuevo()
    for j,w in enumerate([8,8.5,8.5,8.5,8.5,8,7.5,7,6.5,6,5,4]):
        for i in range(-R_(w),R_(w)): q.px(hx+i,yh+4+j,"sk2" if i<-w*.1 and j<8 else "sk1" if i<w*.55 else "sk0")
    q.contorno()
    q.r(hx-6,yh+4,5,1,"sk1"); q.r(hx+1,yh+4,5,1,"sk0"); q.r(hx-4,yh+3+1,6,1,"sk0") # arrugas de la frente
    for s,x in((-1,hx-6),(1,hx+2)): # cuencas y ojos vacíos
        q.r(x,yh+6,4,3,"h0"); q.r(x,yh+9,4,1,"sk0"); q.r(x+(0 if s<0 else 1),yh+10,3,1,"sk0"); q.px(x+(3 if s<0 else 0),yh+8,"sk0")
        q.r(x+1,yh+7,2,2,"g2" if luz>.5 else "l0"); q.px(x+1,yh+7,"l2" if luz>.5 else "l1")
        if luz<.5: q.r(x,yh+6,4,1,"h1")
        q.r(x-(s<0),yh+5+(luz<.5)*0,5,1,"l1"); q.px(x+(-1 if s<0 else 4),yh+6+(luz<.5),"l1")
    q.r(hx-1,yh+7,2,5,"sk1"); q.r(hx-1,yh+7,1,4,"sk2"); q.r(hx-2,yh+11,4,2,"sk1"); q.r(hx-1,yh+12,3,1,"sk0")
    q.px(hx-7,yh+12,"sk0"); q.px(hx-6,yh+13,"sk0"); q.px(hx+5,yh+12,"h0"); q.px(hx+4,yh+13,"h0")
    o.sobre(q); q=nuevo() # barba trenzada
    bl=22; bs=sin(p-.9)*1.2+inc*.3
    for j in range(bl):
        w=5-j*.28 if j<6 else 2.6; x=hx-.5+(-bs*(j/bl)**1.5)+(sin(j*1.1)*.6 if j>6 else 0)
        for i in range(-R_(w),R_(w)+1): q.px(x+i,yh+14+ha*.7+j,"g0" if j in(8,15) else "l2" if i<-w*.3 and j%3 else "l1" if i<w*.5 else "l0")
    q.contorno(); q.r(hx-2,yh+14,4,1,"h0")
    for s in(-1,1):
        for i in range(7): q.r(hx+(i if s>0 else -1-i),yh+13+i*.55,1,2,"l2" if s<0 else "l1")
    if be and .3<u<.55: q.r(hx-1,yh+15,3,1,"h0")
    if ha: q.r(hx-2,yh+14,4,1+ha,"h0")
    o.sobre(q)
    # mesa
    q=nuevo(); q.r(41,82,12,9,"w1"); q.r(41,82,4,9,"w2"); q.r(33,89,28,3,"w1"); q.r(33,89,28,1,"w2"); q.elipse(46.5,76,42,9,"w1"); q.elipse(46.5,73.5,42,8.6,"w3"); q.elipse(46.5,73,40,7.4,"w4")
    for x,y,w in((14,71,20),(50,76,28),(30,78,14),(62,69,12)): q.r(x,y,w,1,"w3")
    q.elipse(68,76,5,1.8,"h1"); q.r(70,77,7,1,"h1") # vino derramado
    o.sobre(q.contorno())
    # vaso volcado y gota
    q=nuevo(); q.r(72,70,8,5,"g0"); q.r(72,70,8,2,"g1"); q.r(71,69,2,7,"g0"); q.r(71,70,1,5,"h0"); q.r(80,71,3,3,"g0"); o.sobre(q.contorno())
    if not el and not be:
        v=(u*2)%1; o.r(77,78+v*v*12,1,2,"h2") if v<.9 else o.r(75,91,4,1,"h2")
    # brazo izquierdo: la cabeza apoyada en el puño
    def brazo(x0,y0,x1,y1,x2,y2,claro):
        q=nuevo(); a,b,c=("sk2","sk2","sk1") if claro else ("sk1","sk1","sk0"); q.lin(x0,y0,x1,y1,4,a,b,c); q.lin(x1,y1,x2,y2,4,a,b,c); o.sobre(q.contorno())
        q=nuevo(); m=.35; q.r(x1+(x2-x1)*.6-1,y1+(y2-y1)*.6,6,3,"g0" if luz<.5 else "g1"); o.sobre(q.contorno()); q=nuevo(); q.elipse(x2+1.5,y2,3.2,3,a); q.r(x2,y2+2,3,1,c); o.sobre(q.contorno())
    if el:
        k=kf(u,(.1,0),(.36,1,"f"),(.8,1),(1,0)); brazo(cx-15,hom+4,22-6*k,70-16*k,(hx-13)*(1-k)+10*k,(yh+17)*(1-k)+(36)*k,True)
    else: brazo(cx-15,hom+4,22,70,hx-13,yh+17-(be and copa*-0),True)
    # brazo derecho con la jarra
    if el: k=kf(u,(.1,0),(.36,1,"f"),(.8,1),(1,0)); mx,my=58+16*k,68-32*k; th=0
    else: mx,my=58-copa*6,68-copa*(68-yh-20); th=-copa*1.35-sin(p)*.03*(not be)
    q=nuevo(); cod=(cx+17+copa*4+(7*kf(u,(.1,0),(.36,1),(.8,1),(1,0)) if el else 0),hom+22-(copa>.4)*4); q.lin(cx+12,hom+4,*cod,5,"h1","h2","h0"); q.lin(*cod,mx,my,4,"sk1","sk1","sk0"); o.sobre(q.contorno())
    q=nuevo(); jarra(q,mx+(3 if copa<.2 else 1),my+4,th); o.sobre(q.contorno()); q=nuevo(); q.elipse(mx,my,3.2,3,"sk1"); q.r(mx-2,my-2,3,1,"sk2"); o.sobre(q.contorno())
    if be and .5<u<.66: k=(u-.5)/.16; o.r(hx-3,yh+17+k*22,1,2,"h2") # la última gota
    if el: # el vino vuelve a subir en espiral
        for i in range(70):
            t=i/70; v=luz*1.15-t
            if v>0:
                a=t*9-u*TAU*2; r=5+t*13; x=mx+3+cos(a)*r*(1-t*.3)-t*(mx-44); y=my-10-t*30+sin(a)*r*.3
                o.r(x,y,2 if t<.7 else 1,2 if t<.7 else 1,"l2" if (i+int(u*40))%9==0 else "h2" if i%3 else "sk1")
        for i in range(10): t=(u*2+i*.618)%1; (chispa(o,8+(i*37)%80,80-t*70,t) if luz>.4 else 0)
    return o

def posfacio(acc,u):
    o=nuevo(); p=u*TAU; el=acc=="elegido"; rie=acc=="reir"; cx=45
    ha=voz("posfacio",u) if acc=="hablar" else 0; br=.5-.5*cos(p); risa=0; sal=0; luz=0; alza=0; inc=sin(p)*.6
    if acc=="hablar": inc=2*sin(p); br=.4+ha*.25
    if rie: risa=kf(u,(0,0),(.12,1),(.8,1),(1,0)); inc=-2*risa; br=risa*abs(sin(p*4))*1.3
    if acc=="saludar": sal=kf(u,(0,0),(.22,1,"f"),(.8,1),(1,0)); inc=sal*1.5
    if el: luz=kf(u,(.24,0),(.34,1,"f"),(.82,1),(1,0)); alza=kf(u,(0,0),(.2,9,"f"),(.28,-1,"a"),(.4,0),(1,0)); br=0; inc=kf(u,(0,0),(.2,-2),(.3,1),(1,0))
    yh=19+br*1.1-(risa*1.5); yt=42+br
    # banco
    q=nuevo(); 
    for x in(20,62): q.r(x,80,6,11,"w1"); q.r(x,80,2,11,"w2")
    q.r(14,76,62,6,"w2"); q.r(14,76,62,2,"w4"); q.r(14,80,62,2,"w1"); o.sobre(q.contorno())
    # báculo: lleva un farolillo de la plaza
    bx,by=80,90-alza
    def baculo():
        q=nuevo(); 
        for y in range(R_(by-74),R_(by)): q.r(bx,y,3,1,"w3"); q.px(bx,y,"w4"); q.px(bx+2,y,"w2"); (q.r(bx,y,3,1,"g1") if (R_(by)-y) in(2,3,60,61) else 0)
        for i in range(40): # gancho
            a=pi+i/39*pi*1.35; q.r(bx-5.5+cos(a+pi)*-6.5*-1,by-74+sin(a)*6.5,3,3,"w3" if i%5 else "w4")
        o.sobre(q.contorno()); q=nuevo(); girado(q,bx-12,by-72,sin(p-.8)*.16+(risa*sin(p*4)*.15),papel(.95,luz+sin(p*2)*.4),16); o.sobre(q.contorno())
    baculo()
    # piernas y sandalias
    q=nuevo()
    for x in(25,50): q.r(x,76,16,11,"l1"); q.r(x,76,5,11,"l2"); q.r(x+12,76,4,11,"l0"); q.r(x,85,16,2,"g1"); q.r(x+8,85,8,2,"g0")
    o.sobre(q.contorno()); q=nuevo()
    for x in(25,52): q.r(x,87,12,4,"sk1"); q.r(x,87,6,2,"sk2"); q.r(x-1,90,14,2,"w1"); q.r(x+4,87,2,4,"g0"); q.r(x+8,87,2,4,"g0")
    o.sobre(q.contorno())
    # cuerpo redondo
    q=nuevo()
    for j in range(40):
        t=j/39; w=13+12*sin(min(1,t*1.35)*pi/2)+br*1.2*(t>.3); w-=max(0,t-.86)*22; x=cx-.5+inc*(1-t)
        for i in range(-R_(w),R_(w)+1): v=(i+w)/(2*w); q.px(x+i,yt-4+j,"l2" if v<.5 and not (v>.42 and t>.5) else "l1" if v<.82 else "l0")
    for k in range(3): # pliegues de la panza
        for i in range(-14+k*3,10-k): q.px(cx+i+inc*.3,yt+20+k*5+R_((i/14)**2*-3),"l0" if k else "l1")
    for j in range(33): # manto dorado cruzado
        x=cx-18+j*.95+inc*(1-j/33); q.r(x,yt-3+j,11,1,"g1"); q.r(x,yt-3+j,2,1,"g2"); q.r(x+8,yt-3+j,3,1,"g0")
        if j%6==3: q.r(x+4,yt-3+j,2,2,"a1")
    yc=R_(yt+25); w=R_(13+12*sin(min(1,29/39*1.35)*pi/2)+br*1.2); q.r(cx-w,yc,2*w,4,"a1"); q.r(cx-w,yc,16,2,"a2"); q.r(cx+10,yc,w-10,4,"a0"); q.r(cx-3,yc-1,6,6,"g1"); q.r(cx-2,yc,2,2,"g2"); q.r(cx+1,yc+3,2,2,"g0")
    o.sobre(q.contorno())
    hx=cx+inc*1.3
    # cabeza
    q=nuevo(); q.r(hx-15,yh+7,4,6,"sk1"); q.r(hx+11,yh+7,4,6,"sk0"); q.r(hx-15,yh+12,3,2,"g1"); q.r(hx+12,yh+12,3,2,"g0"); o.sobre(q.contorno()); q=nuevo()
    q.elipse(hx-.5,yh+8,13,12,"sk1"); q.elipse(hx-2,yh+7,10.5,10,"sk2"); q.contorno()
    f=u if not rie else .5; cerr=risa>.4 or sal>.4 or (acc=="quieto" and .55<u<.64)
    for s,x in((-1,hx-6),(1,hx+4)):
        x=R_(x); yy=R_(yh+6)
        if cerr: q.px(x-1,yy+1,"k"); q.r(x,yy,2,1,"k"); q.px(x+2,yy+1,"k")
        else: q.r(x,yy-1,2,3,"k" if luz<.5 else "g2"); q.px(x,yy-1,"l2")
        q.r(x-1,yy-4-(risa>.4),4,2,"g0"); q.px(x-1,yy-4-(risa>.4),"g1")
        q.r(x-(3 if s<0 else -1),yy+3,4,2,"sk0")
    q.r(hx-3,yh+7,6,4,"sk1"); q.r(hx-3,yh+7,3,2,"sk2"); q.r(hx-2,yh+10,5,1,"sk0"); o.sobre(q)
    # barba rizada
    q=nuevo(); bj=risa*abs(sin(p*4))*1.5+ha*.6
    for i,(a,b,r) in enumerate([(-12,11,3),(11,11,3),(-11,15,3.6),(10,15,3.6),(-8,19,4),(7,19,4),(-4,22,4.2),(3,22,4.2),(0,25,3.6),(0,18,5)]):
        x=hx-.5+a; y=yh+b+bj*(b/25)+sin(p-b*.1)*.3; q.elipse(x,y,r,r,"g0"); 
    for a,b in((-12,10),(-11,14),(-8,18),(-4,21),(3,21),(0,24),(7,17),(-1,17)): q.elipse(hx-1+a,yh+b+bj*(b/25),1.5,1.3,"g1"); q.px(hx-2+a,yh+b-1+bj*(b/25),"g2")
    q.contorno()
    for s in(-1,1): q.elipse(hx-.5+s*4.5,yh+13,4.4,2.3,"g1" if s<0 else "g0"); q.px(hx+s*8,yh+11,"g1")
    ab=3 if risa>.4 or sal>.4 else 1+(ha+1)//2; q.r(hx-3,yh+15,6,ab,"h0"); (q.r(hx-3,yh+15,6,1,"l2") if ab>1 else 0); (q.r(hx-1,yh+17,3,1,"sk0") if ab>2 else 0)
    o.sobre(q)
    # corona: un pueblo con las ventanas encendidas
    q=nuevo(); Y=yh-4-(alza>3)*1; q.r(hx-12,Y-1,24,3,"g0"); q.r(hx-12,Y-1,14,1,"g1")
    for i,(a,w,h,tj) in enumerate([(-12,6,6,0),(-6,5,9,1),(-1,6,13,2),(5,4,8,0),(9,4,6,1)]):
        x=R_(hx+a); y=R_(Y-1-h); q.r(x,y,w,h,"m3" if i<2 else "m2" if i<4 else "m1"); q.r(x+w-1,y,1,h,"m1")
        if tj==1: [q.r(x+k-0,y-1-k,w-2*k,1,"h2" if k<1 else "h1") for k in range(w//2+1)]
        elif tj==2: [q.r(x+k,y-1-k,w-2*k,1,"a1") for k in range(3)]
        else: [q.r(x+k,y-1,1,1,"m2") for k in range(0,w,2)]
        for n in range(1+(h>7)+(h>11)):
            on=luz>.5 or (i*3+n*5+int(u*3+.01))%4; q.r(x+1+(n%2)*(w>4),y+2+n*3,2,2,"g2" if on and luz<.5 else "l2" if luz>.5 else "m0")
    o.sobre(q.contorno())
    # brazos
    def brazo(pts,claro=True):
        q=nuevo(); 
        for (a,b),(c,d) in zip(pts,pts[1:]): q.lin(a,b,c,d,7,"l2" if claro else "l1","l2" if claro else None,"l1" if claro else "l0")
        o.sobre(q.contorno()); x,y=pts[-1]; q=nuevo(); q.r(x-1,y-1,8,3,"g1" if claro else "g0"); o.sobre(q.contorno())
    hy=by-38; brazo([(cx+16+inc,yt+2),(cx+26,yt+14),(bx-5,hy+2)],False); q=nuevo(); q.elipse(bx+1,hy+1,4.2,4,"sk1"); q.r(bx-2,hy-2,4,2,"sk2"); [q.r(bx-2,hy+k,6,1,"sk0") for k in(1,3)]; o.sobre(q.contorno())
    if sal>0: 
        on=sin(u*TAU*4)*3.5*sal; mx,my=18*(1-sal)+(9+on)*sal,66*(1-sal)+28*sal; brazo([(cx-24+inc,yt+2),(18-sal*5,yt+15-sal*3),(mx,my+4)]); q=nuevo(); q.elipse(mx+2.5,my,4.4,4.2,"sk2"); [q.r(mx-1+k*2.4,my-7+(k in(0,3)),2,4,"sk2") for k in range(4)]; q.r(mx+6,my-2,3,2,"sk1"); q.r(mx,my+2,5,1,"sk1"); o.sobre(q.contorno())
    else:
        bm=-4*risa*abs(sin(p*4))-(2.5*(1-cos(p*2)) if acc=="hablar" else 0); k=kf(u,(.24,0),(.36,1,"f"),(.82,1),(1,0)) if el else 0; mx,my=20-8*k,64+bm-20*k; brazo([(cx-24+inc,yt+2),(17,yt+15-4*k),(mx,my)]); q=nuevo()
        if k<.3: # jarra de cerveza en la rodilla
            x,y=mx+1,my-3; q.r(x,y,11,12,"w3"); q.r(x,y,3,12,"w4"); q.r(x+8,y,3,12,"w2"); q.r(x,y+3,11,1,"s2"); q.r(x,y+9,11,1,"s2"); [q.elipse(x+2+i*3.3,y-.5-(i==1),2.2,2,"l2") for i in range(3)]; q.r(x+9,y+1,1,2,"l1")
            q.r(x-3,y+2,3,2,"w2"); q.r(x-3,y+7,3,2,"w2"); q.r(x-4,y+3,2,5,"w2"); o.sobre(q.contorno()); q=nuevo(); q.elipse(mx,my+4,4,4,"sk2"); [q.r(mx-2,my+2+i*2,6,1,"sk1") for i in(1,2)]
        else: q.elipse(mx+2,my,4.4,3.4,"sk2"); [q.r(mx-2+i*2.3,my-5,2,4,"sk2") for i in range(4)]; q.r(mx-1,my+2,6,1,"sk1")
        o.sobre(q.contorno())
    if risa>.4:
        for s in(-1,1):
            v=(u*4)%1; o.r(hx+s*(17+v*4),yh+4-v*3,2,1,"l2"); o.r(hx+s*(17+v*4),yh+9,2,1,"l1")
    if el:
        if .27<u<.5: # golpe del báculo en el suelo
            k=(u-.27)/.23
            for i in range(160):
                a=i*TAU/160; x,y=bx+1+cos(a)*(4+k*40),91+sin(a)*(2+k*12)
                if i%5<4-k*2 and y<95: o.px(x,y,"g2" if k<.5 else "g1")
        for i in range(12): # luces de vecinos que acuden
            a=i*TAU/12+u*TAU; r=(44-12*luz)*(.96+.04*sin(i)); x,y=46+cos(a)*r,50+sin(a)*r*.82
            if luz>.15: chispa(o,x,y,.2 if (i+int(u*20))%4==0 else .6)
    return o
DIOSES={"etilio":(etilio,[("quieto",14,120,1),("hablar",16,105,1),("beber",26,85,0),("elegido",24,75,0)]),"posfacio":(posfacio,[("quieto",14,105,1),("hablar",16,90,1),("saludar",20,70,0),("reir",20,62,0),("elegido",24,75,0)])}
def exporta(n,d="../dioses"):
    fn,ac=DIOSES[n]; os.makedirs(d+"/tiras",exist_ok=True); r=Image.new("RGBA",(W*max(a[1] for a in ac),H*len(ac)))
    for j,(a,k,ms,b) in enumerate(ac):
        im=Image.new("RGBA",(W*k,H))
        for f in range(k): im.paste(fn(a,fase(f,k,b)).img(),(f*W,0))
        im.save(f"{d}/tiras/{n}_{a}.png",optimize=True); r.paste(im,(0,j*H))
    r.save(f"{d}/{n}.png",optimize=True)
if __name__=="__main__":
    for n in sys.argv[1:] or DIOSES: exporta(n)
    json.dump({n:{"cuadro":[W,H],"pies":[56,108],"animaciones":[{"nombre":a,"archivo":f"tiras/{n}_{a}.png","fila":i,"cuadros":k,"ms":ms,"fps":round(1000/ms,1),"bucle":bool(b)} for i,(a,k,ms,b) in enumerate(ac)]} for n,(_,ac) in DIOSES.items()},open("../dioses/animaciones.json","w"),indent=1,ensure_ascii=False)
