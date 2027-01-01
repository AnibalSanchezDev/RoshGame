"""Monta la sala de 320x180 y exporta los PNG sueltos."""
import sys, os, json, numpy as np
from PIL import Image
from base import *; import bar, campo, campesino
W,H=320,180
SUELO=48
# mueble, x, y superior, línea de apoyo (y), colisión (x,y,w,h)
def muebles(p):
    return [("barra",bar.barra(p),14,62,98,(14,80,112,18)),
     ("barril",bar.barril(p),136,46,71,(137,60,18,11)),("anfora",bar.anfora(p),157,47,70,(159,62,12,8)),
     ("barril",bar.barril(p),296,46,71,(297,60,18,11)),("anfora",bar.anfora(p),281,50,73,(283,66,12,8)),
     ("taburete",bar.taburete(p),34,97,114,(37,106,10,7)),("taburete",bar.taburete(p),82,98,115,(85,107,10,7)),
     ("mesa",mesa_puesta(p),20,128,161,(24,136,40,24)),("taburete",bar.taburete(p),70,142,159,(73,151,10,7)),
     ("barril",bar.barril(p),298,150,175,(299,164,18,11))]
def mesa_puesta(p):
    o=bar.mesa(p); bar.jarra(o,12,14); bar.copa(o,32,16); o.r(21,8,4,5,"l2"); o.r(24,8,1,5,"l1"); o.px(22,7,"k"); o.r(22,5,1,2,"g2"); o.px(22,4,"g1"); o.r(19,13,8,1,"g0"); return o
CAMPO=(176,48)
def fondo(p):
    o=bar.suelo(p,W,H); pa=bar.pared(p,W); o.pega(pa,0,0)
    for y,c in((48,"w1"),(49,"w1"),(50,"w2"),(51,"w2")): 
        for x in range(W):
            if y<51 or x%2: o.px(x,y,c)
    for x in(0,126,214,310): o.pega(bar.viga(p),x,5)
    o.pega(bar.estante(p),34,15); o.pega(bar.tapiz(p),159,15); o.pega(bar.ventana(p,p is PALETAS["arena"]),250,14)
    o.pega(bar.alfombra(p),92,118)
    for n,s,x,y,b,c in muebles(p): sombra(o,c)
    o.pega(campo.grieta(p),*CAMPO)
    return o
OSC={"w4":"w3","w3":"w2","w2":"w1","w1":"w0","a2":"a1","a1":"a0","a0":"s0","g1":"g0","g0":"w2"}
def sombra(o,c):
    """Sombra sin transparencias: baja cada color un paso dentro de su rampa."""
    inv={rgb(v):k for k,v in o.pal.items()}
    x,y,w,h=c; cx,cy=x+w/2+2,y+h-1.5; rx,ry=w/2+3,max(3.5,h*.3)
    for j in range(int(cy-ry),int(cy+ry)+1):
        for i in range(int(cx-rx),int(cx+rx)+1):
            if 0<=i<o.w and 0<=j<o.h and (abs((i-cx)/rx)**3+abs((j-cy)/ry)**2)<1:
                k=inv.get(tuple(int(v) for v in o.a[j,i,:3])); 
                if k in OSC: o.px(i,j,OSC[k])
def sombra_pj(im,p,x,y):
    o=L(W,H,p); o.a=np.array(im); sombra(o,(x-7,y-7,10,7)); im.paste(o.img())
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16-.47
LAMP=[(70,30,112),(196,28,84),(44,136,62),(146,122,74),(262,34,46)]
def luz(nombre):
    """Capa para multiplicar. Escalones con trama, sin degradados suaves."""
    amb,lam,_=LUZ[nombre]; yy,xx=np.mgrid[0:H,0:W]; L_=np.zeros((H,W))
    for x,y,r in LAMP:
        d=np.hypot(xx-x,(yy-y-14)*1.15)/r; L_=np.maximum(L_,np.clip(1.25-d,0,1))
    n=4; q=np.clip(np.round(L_*n+B4[yy%4,xx%4]*.55),0,n)/n
    out=np.array(amb)*(1-q[...,None])+np.array(lam)*q[...,None]
    d=np.hypot(xx-232,(yy-132)*1.5)/78; rr=np.clip(np.round(np.clip(1.15-d,0,1)*3+B4[yy%4,xx%4]*.55),0,3)/3
    rojo=np.array((255,70,96)) if nombre!="arena" else np.array((255,112,116))
    out=out*(1-rr[...,None]*.5)+rojo*rr[...,None]*.5
    return Image.fromarray(out.astype(np.uint8))
def monta(nombre,f=0,pj=((140,128,"abajo",0,0),)):
    p=PALETAS[nombre]; im=fondo(p).img()
    cosas=[(b,s,x,y) for _,s,x,y,b,_ in muebles(p)]+[(campo_y,campo_s(p,f),*CAMPO)]
    cosas.append((60,bar.tabernero(p)[f//3%4],62,47))
    for x,y,d,m,k in pj: sombra_pj(im,p,x,y); cosas.append((y,campesino.cuadro(p,d,m,k),x-12,y-31))
    for b,s,x,y in sorted(cosas,key=lambda c:c[0]): im.alpha_composite(s.img(),(x,y))
    for x in(62,188): im.alpha_composite(bar.lampara(p,f//3%4).img(),(x,6))
    a=np.asarray(im.convert("RGB")).astype(float)*np.asarray(luz(nombre))/255
    out=Image.fromarray(a.astype(np.uint8)).convert("RGBA")
    # lo que brilla no se oscurece
    out.alpha_composite(brillo(campo_s(p,f)).img(),CAMPO)
    for x in(62,188): out.alpha_composite(brillo(bar.lampara(p,f//3%4)).img(),(x,6))
    return out
campo_y=144
def campo_s(p,f): return campo.cuadro(p,f)
def brillo(o):
    q=L(o.w,o.h,o.pal); ok=[rgb(o.pal[c]) for c in("r1","r2","r3","g2")]
    m=np.zeros((o.h,o.w),bool)
    for c in ok: m|=(o.a[...,:3]==c).all(-1)
    q.a[m&(o.a[...,3]>0)]=o.a[m&(o.a[...,3]>0)]; return q
if __name__=="__main__":
    for n in sys.argv[1:] or PALETAS: monta(n).resize((W*4,H*4),0).save(f"/tmp/e_{n}.png")
