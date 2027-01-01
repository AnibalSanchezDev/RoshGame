"""Campesino: cuadros de 24x32, 6 columnas. Filas: quieto abajo/lado/arriba, andar abajo/lado/arriba."""
import math
from base import L
M={"k":"k","H":"h1","h":"h0","J":"h2","S":"sk1","s":"sk0","L":"sk2","e":"k","T":"l1","t":"l0","U":"l2",
   "c":"a0","C":"a1","D":"a2","r":"w1","g":"g1","P":"w2","p":"w1","B":"w1","b":"w0"}
CAB={
"abajo":["....kkkkkkk....","..kkHJJHHHHkk..",".kHJJJJHHHHHHk.",".kJJJHHHHHHHHk.","kHJHHHHJHHHHHhk","kHHHHHJHHHhHHhk","kHHHHJLhHHLhHhk",
         "khHhLLLLhLLLhhk","khhLLeLLLeLLhhk",".khSLeLLLeLShk.",".kkSSLLLLLSSkk.","...ksSSSSSsk..."],
"lado":["....kkkkkkk....","..kkHJJJHHHkk..",".kHJJJJHHHHHHk.","kHHJJHHHHHHHHhk","kHHHHHHHHJHHHhk","kHHHHHHHJHHLHk.","khHHHHHHHLLLLk.",
        "khhHHhSLhLLeLk.",".khhHhSSLLLeLLs",".kkhhhsSLLLLLk.","...khhsSSSLSk..","....kkkssssk..."],
"arriba":["....kkkkkkk....","..kkHJJHHHHkk..",".kHJJJJHHHHHHk.",".kJJJHHHHHHHHk.","kHJHHHHHHJHHHhk","kHHHHHHHJHHHHhk","kHHHJHHHHHHHHhk",
          "khHJHHHHHHHhHhk","khHHHHhHHhHHhhk",".khhHhHHhhHhhk.",".kkhhhhHhhhhkk.","...kkhhhhhkk..."]}
TOR={
"abajo":["...kcCDDDCck...","..kTcCCCCCctk..","..kUUcCCDcUTk..","..kUUUUCDTTtk..","..kTUUUTUTTtk..","..kprrrggrrpk..","..kTUUTTTTttk..","..kTUTTkTTttk.."],
"lado":["....kcCDDCk....","....kcCCCCCk...","...kTUcCCcUk...","...ktTUUUUUk...","...ktTTUUUTk...","...kprrrrrgk...","...ktTTUUTTk...","...ktTTTTTTk..."],
"arriba":["...kcCCDDCck...","..kTcCCCCCctk..","..kUUcCCcTTtk..","..kUUTcCCTTtk..","..kTUTTcCTTtk..","..kprrrrrrrpk..","..kTUTTTTTttk..","..kTUTTTTTttk.."]}

def cuadro(pal,dir,mov,f):
    o=L(24,32,pal); X=4; f6=f*math.tau/6
    if mov: bob=[0,-1,0,0,-1,0][f]; cab=bob
    else: bob=0; cab=[0,0,1,1][f%4]
    ytor=17+bob; yp=25
    def pierna(x,dx,lev,osc,largo=5):
        for j in range(largo+bob*0-lev):
            xx=x+round(dx*j/(largo-1)); c="w1" if osc else "w2"
            fin=j>=largo-lev-2
            o.r(xx,yp+j-(1 if bob and j==0 else 0),3,1 if not(bob and j==0) else 2,("w0" if osc else "w1") if fin else c)
        if dir=="lado": o.px(x+round(dx)+3,yp+largo-lev-1,"w0" if osc else "w1")
    sw=math.cos(f6) if mov else 0
    # cola del pañuelo, por detrás
    def cola(x0,y0,n,sent):
        for i in range(n):
            y=y0+round((math.sin(f*(math.tau/(6 if mov else 4))-i*.8)*1.3 if mov else math.sin(f*math.tau/4-i*.6)*.6)+ (i*.25 if mov else i*.95))
            x=x0+sent*(i if mov else i//2)
            o.r(x,y,1,3 if i<n-3 else 2,"a1" if i%4 else "a0"); o.px(x,y,"a2" if i%4 else "a1")
    if dir=="lado":
        cola(X+4,17+bob,9 if mov else 7,-1)
        # brazo lejano
        bx=round(-3*sw)
        for j in range(5): o.r(X+6+round(bx*j/4),ytor+2+j,3,1,"l0" if j<4 else "sk0")
        lev=lambda a:round(max(0,math.sin(a))*2) if mov else 0
        pierna(X+6,-4*sw if mov else -1,lev(f6),True); pierna(X+6,4*sw if mov else 1,lev(f6+math.pi),False)
    else:
        li=[0,2,1,0,0,0][f] if mov else 0; ld=[0,0,0,0,2,1][f] if mov else 0
        pierna(X+4,0,li,False); pierna(X+8,0,ld,False)
        b1=round(1.4*sw); 
        for lado,b in((1,b1),(12,-b1)):
            if dir=="arriba": b=-b
            for j in range(6): o.r(X+lado,ytor+2+j-max(0,b)*(j>3),2,1,("l1" if lado==1 else "l0") if j<4 else "sk1")
    o.contorno()
    o.txt(X,ytor-0,TOR[dir],M)
    if dir=="lado": # brazo cercano
        bx=3*sw
        pts=[(X+6+round(bx*j/5),ytor+2+j) for j in range(6)]
        for x,y in pts: o.r(x-1,y,5,1,"k") if y>ytor+2 else None
        for j,(x,y) in enumerate(pts): o.r(x,y,3,1,"l2" if j<2 else "l1" if j<4 else "sk1")
        for j,(x,y) in enumerate(pts): o.px(x,y,"l1" if j<2 else "l0" if j<4 else "sk0")
        x,y=pts[-1]; o.r(x,y+1,3,1,"k")
    if dir=="arriba": cola(X+8,20+bob,7,1)
    o.txt(X,6+cab,CAB[dir],M)
    if dir=="abajo" and not mov and f==3:  # parpadeo
        for x in(5,9): o.px(X+x,14+cab,"sk2"); o.r(X+x-1,15+cab,2,1,"sk0")
    return o
def hoja(pal):
    h=L(144,192,pal)
    for r,(m,d) in enumerate((m,d) for m in(0,1) for d in("abajo","lado","arriba")):
        for f in range(6 if m else 4): h.pega(cuadro(pal,d,m,f),f*24,r*32)
    return h
if __name__=="__main__":
    from base import PALETAS; from PIL import Image
    for t in TOR.values():
        for f in t: assert len(f)==15,f
    for t in CAB.values():
        for f in t: assert len(f)==15,f
    i=hoja(PALETAS["taberna"]).img(); b=Image.new("RGBA",i.size,"#b56c4a"); b.alpha_composite(i); b.resize((1152,1536),0).save("/tmp/c.png")
