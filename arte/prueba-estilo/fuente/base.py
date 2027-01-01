"""Paletas y utilidades. Cada color tiene nombre, así que cambiar de paleta redibuja todo."""
import numpy as np
from PIL import Image

NOMBRES = "k w0 w1 w2 w3 w4 m0 m1 m2 m3 s0 s1 s2 g0 g1 g2 a0 a1 a2 sk0 sk1 sk2 h0 h1 h2 l0 l1 l2 r0 r1 r2 r3".split()
# k contorno | w madera | m muro | s piedra | g oro | a azul/turquesa | sk piel | h pelo | l lino | r magia oscura
def P(s): return dict(zip(NOMBRES, s.split()))
PALETAS = {
 "taberna": P("20152b 3b2238 5f3340 8a4b41 b56c4a d99a5e 4d3550 7d5560 b08272 d9b48f 2e2740 4f4560 7b7088 9a5a2c e0a03c ffe08a 1b4a5a 2b8282 74c9a8 a85a4e dc9168 f8c796 47233a 7c3a3c b9603f 8d7a80 cdb99a f6ead0 3a0a22 8f0d2e e5173f ff8a7a"),
 "presagio": P("0f0e22 1c1b3a 2e2b56 463f74 655a92 8d80b4 1d2448 2f3b68 4a5b8c 7888b4 161a34 2c3458 515e88 8a4a3a e8964a ffe2a0 124058 1e7a8c 6fd6cf 8a4a62 c97f7c f4bf9e 2a1c40 523058 8a4c6c 5a648e 9aa6c6 e4e9f4 32082a 950a38 fa1846 ff94a0"),
 "arena": P("2a1a2e 5a3434 875040 b37a50 d4a468 ecca8c 8a6658 b8926c dcbc8a f4e0b4 5b4a5c 8c7878 bcaa98 a8642c e6a830 fff0a0 1c3c78 2468a8 6cc0d0 a05a48 cc8858 eebc88 32202c 5c3634 8c5440 a89484 dccaa8 fffaec 400c20 9c1028 e01a34 ff9078"),
}
LUZ = {  # color de sombra ambiente, color de lámpara, mínimo de luz
 "taberna": ((132,104,168),(255,238,205),0),
 "presagio": ((120,128,200),(255,226,180),0),
 "arena": ((196,176,200),(255,250,232),0),
}
def rgb(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))

class L:
    """Lienzo RGBA con dibujo por nombre de color."""
    def __init__(s,w,h,pal): s.w,s.h,s.pal=w,h,pal; s.a=np.zeros((h,w,4),np.uint8)
    def px(s,x,y,c):
        x,y=int(x),int(y)
        if 0<=x<s.w and 0<=y<s.h and c: s.a[y,x]=(*rgb(s.pal[c]),255)
    def r(s,x,y,w,h,c):
        x0,y0,x1,y1=max(x,0),max(y,0),min(x+w,s.w),min(y+h,s.h)
        if x1>x0 and y1>y0: s.a[y0:y1,x0:x1]=(*rgb(s.pal[c]),255)
    def caja(s,x,y,w,h,c,b="k"):
        s.r(x,y,w,h,b); s.r(x+1,y+1,w-2,h-2,c)
    def borra(s,x,y): s.a[y,x]=0
    def elipse(s,cx,cy,rx,ry,c):
        for y in range(int(cy-ry)-1,int(cy+ry)+2):
            for x in range(int(cx-rx)-1,int(cx+rx)+2):
                if ((x-cx)/rx)**2+((y-cy)/ry)**2<=1: s.px(x,y,c)
    def txt(s,x,y,filas,m,flip=False):
        for j,f in enumerate(filas):
            if flip: f=f[::-1]
            for i,ch in enumerate(f):
                if ch in m: s.px(x+i,y+j,m[ch])
    def pega(s,o,x,y):
        for j in range(o.h):
            for i in range(o.w):
                if o.a[j,i,3] and 0<=x+i<s.w and 0<=y+j<s.h: s.a[y+j,x+i]=o.a[j,i]
    def contorno(s,c="k"):
        m=s.a[...,3]>0; n=np.zeros_like(m)
        n[1:]|=m[:-1]; n[:-1]|=m[1:]; n[:,1:]|=m[:,:-1]; n[:,:-1]|=m[:,1:]
        s.a[n&~m]=(*rgb(s.pal[c]),255)
    def img(s): return Image.fromarray(s.a)
