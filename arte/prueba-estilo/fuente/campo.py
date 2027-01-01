"""Campo magnético: obelisco partido, líneas de fuerza y suelo infectado. 12 cuadros de 112x112."""
import math, random
from base import L
N=12; CX,CY=56,66  # centro del imán; el suelo queda en y=92
def grieta(pal):
    o=L(112,112,pal); R=random.Random(4)
    for a in range(11):
        an=a*math.tau/11+R.uniform(-.2,.2); giro=R.choice((-1,1)); x,y=56.,92.
        for i in range(R.randrange(22,44)):
            if i%5==0: giro=-giro; an+=giro*R.uniform(.35,.8)
            x+=math.cos(an); y+=math.sin(an)*.6
            o.px(x,y,"r1" if i<26 else "r0"); 
            if i<32: o.px(x,y+1,"r0")
            if i<15 or i%11==0: o.px(x,y,"r2")
    o.elipse(56,92,15,6,"r0"); o.elipse(56,92,12,4.3,"k"); 
    return o
def linea(L_):
    """Línea de dipolo r=L·sen²θ con el eje en vertical."""
    pts=[]; n=int(L_*6)
    for i in range(n+1):
        t=.16+(math.pi-.32)*i/n; r=L_*math.sin(t)**2*1.0
        p=(round(r*math.sin(t)),round(-r*math.cos(t)*1.55))
        if not pts or pts[-1]!=p: pts.append(p)
    return pts
LIN=[linea(v) for v in(15,26,38,51)]
def obelisco(pal,f):
    o=L(20,56,pal); fl=round(math.sin(f*math.tau/N)*1.4)
    def bloque(y0,y1,w0,w1,ab=0):
        for y in range(y0,y1):
            w=round(w0+(w1-w0)*(y-y0)/max(1,y1-y0-1)); x=10-w
            o.r(x,y,w*2,1,"s0"); o.r(x,y,max(1,w),1,"s1"); o.px(x,y,"s2")
    y=2-fl
    bloque(max(y,0),y+6,1,5); bloque(y+6,y+23,5,6)
    for i,d in enumerate([0,1,2,1,2,0]): o.r(5+i*2,y+23,2,d+1,"s1" if i<3 else "s0")
    y2=32+fl
    for i,d in enumerate([1,2,0,2,1,2]): o.r(4+i*2,y2-d,2,d+1,"s1" if i<3 else "s0")
    bloque(y2+1,y2+17,6,7)
    o.contorno()
    b=["r2","r3","r2","r1"][(f//3)%4]
    o.txt(6,y+8,["...R....",".RRRRR..","R.R.R.R.",".RRRRR..","...R....","..R.R...","..R.R..."],{"R":b})
    o.txt(7,y2+5,["R.R.R.","RRRRR.","..R...","RRRRR.","R.R.R."],{"R":b})
    return o
def cuadro(pal,f,fondo=True):
    o=L(112,112,pal); R=random.Random(8)
    def lin(k,lado,delante):
        p=LIN[k]; n=len(p); per=[14,18,24,30][k]
        # el número de píxeles que avanza en un ciclo es exactamente un periodo
        for i,(dx,dy) in enumerate(p):
            u=((i-f*per/N)%per)/per
            c=("r3" if u>.84 else "r2" if u>.4 else "r1") if k<3 else ("r3" if u>.9 else "r2" if u>.6 else "r1" if u>.25 else None)
            if k==2 and u<.12: c=None
            if c: o.px(CX+lado*(dx+3)-(lado<0),CY+dy,c)
            if c and k<2 and u>.3: o.px(CX+lado*(dx+4)-(lado<0),CY+dy,"r1" if u>.6 else "r0")
    for k in(3,2,1,0):
        for s in(-1,1): lin(k,s,0)
    # núcleo entre las dos mitades
    ob=obelisco(pal,f); o.pega(ob,46,CY-30)
    r=3.6+math.sin(f*math.tau/N*2)*.7
    o.elipse(CX-.5,CY-.5,r+1.2,r+1.2,"r1"); o.elipse(CX-.5,CY-.5,r,r,"r2"); o.elipse(CX-.5,CY-.5,r-1.8,r-1.8,"r3"); o.px(CX-1,CY-2,"l2")
    for i in range(3): # rayo corto
        a=f*2.4+i*2.1; 
        for d in range(5,9): o.px(CX-.5+math.cos(a+d*.13)*d,CY-.5+math.sin(a+d*.13)*d,"r3" if d<7 else "r2")
    # metal atrapado en órbita: clavos, moneda y herradura
    for i,(rad,t) in enumerate([(30,"c"),(41,"h"),(35,"m"),(24,"c")]):
        a=-(f/N)*math.tau/1+i*1.75; x=CX+math.cos(a)*rad; y=CY+4+math.sin(a)*rad*.38
        if math.sin(a)<-.1 and abs(x-CX)<9: continue
        x,y=round(x),round(y)
        if t=="c":
            for d in range(-2,3): o.px(x+round(d*math.cos(a*2)),y+round(d*math.sin(a*2)),"s2" if d<1 else "s1")
            o.px(x,y-1,"l2")
        elif t=="m": o.r(x-1,y-2,3,4,"g1"); o.r(x-2,y-1,5,2,"g1"); o.px(x-1,y-1,"g2"); o.px(x+1,y+1,"g0")
        else: o.txt(x-3,y-3,[".sss.","sl.ss","s...s","s...s","ss.ss"],{"s":"s2","l":"l2"})
    # chispas que suben
    for i in range(9):
        ph=(f/N+i*.37)%1; x=CX-26+R.randrange(53); y=96-ph*R.randrange(20,48)
        o.px(x,y,"r3" if ph<.3 else "r2" if ph<.7 else "r1")
    return o
