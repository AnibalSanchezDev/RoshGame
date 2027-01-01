"""Piezas del bar: suelo, pared y muebles. Cada función devuelve un lienzo suelto."""
import random, math
from base import L
def suelo(pal,w,h,semilla=3):
    o=L(w,h,pal); R=random.Random(semilla)
    for j in range(0,h,8):
        x=-R.randrange(40); 
        while x<w:
            n=R.choice([40,48,56,64]); c=R.choice(["w3"]*5+["v"])
            for y in range(j,min(j+8,h)):
                o.r(x,y,n,1,"w3")
            o.r(x,j+7,n,1,"w2"); o.r(x+n-1,j,1,7,"w2")
            # veta: pocas líneas largas, nunca ruido
            for _ in range(R.choice([1,1,2])):
                vx=x+3+R.randrange(n-22); vl=R.randrange(6,16); vy=j+R.choice([2,4,5])
                if c=="v": o.r(vx,vy,vl,1,"w2")
                else: o.r(vx,j+1,vl,1,"w4")
            o.px(x+2,j+3,"w2"); o.px(x+n-4,j+3,"w2")
            x+=n
    return o
def pared(pal,w):
    """48 px de alto: remate, friso pintado, yeso y zócalo de piedra."""
    o=L(w,48,pal); R=random.Random(5)
    o.r(0,0,w,48,"m2"); o.r(0,0,w,5,"w0"); o.r(0,4,w,1,"w2"); o.r(0,5,w,1,"k")
    # friso de flores de loto
    o.r(0,6,w,8,"a0"); o.r(0,6,w,1,"g1"); o.r(0,13,w,1,"g0")
    for x in range(-4,w,12):
        o.txt(x,7,["...g...","..gGg..","a.gGg.a","Aa.g.aA",".AaaaA.","..AAA.."],{"g":"g0","G":"g1","a":"a2","A":"a1"})
        o.px(x+9,9,"g1"); o.px(x+9,10,"g0")
    o.r(0,14,w,2,"m1")
    # yeso
    for _ in range(w//7):
        x,y=R.randrange(w),R.randrange(18,33); n=R.randrange(3,9); c=R.choice(["m3","m3","m1"])
        o.r(x,y,n,1,c); o.r(x+2,y+1,max(1,n-4),1,c)
    # zócalo de sillares
    o.r(0,35,w,13,"s1"); o.r(0,35,w,1,"s2"); o.r(0,34,w,1,"m1")
    for f,y in enumerate((36,42)):
        o.r(0,y+5,w,1,"s0")
        for x in range(-8*f-3,w,17):
            o.r(x,y,1,6,"s0"); o.r(x+2,y,R.randrange(5,12),1,"s2")
    o.r(0,47,w,1,"k")
    return o
def viga(pal):
    o=L(10,43,pal); o.r(0,0,10,43,"k"); o.r(1,0,8,42,"w2"); o.r(1,0,2,42,"w3"); o.r(7,0,2,42,"w1")
    for y in(9,21,30): o.r(4,y,1,6,"w1")
    o.r(0,38,10,5,"k"); o.r(1,38,8,4,"s1"); o.r(1,38,8,1,"s2"); o.r(0,0,10,3,"k"); o.r(0,1,10,2,"w3")
    return o
def ventana(pal,dia=False):
    o=L(24,22,pal); o.caja(0,0,24,22,"w2"); o.r(1,1,22,1,"w4"); o.caja(3,3,18,15,"a2" if dia else "a0")
    if not dia:
      for x,y in((5,6),(8,4),(9,10),(19,12),(13,12)): o.px(x,y,"l2")
    o.elipse(16,8,2.4,2.4,"l2"); o.r(15,7,2,1,"g2"); o.px(17,9,"l1")
    # pirámide lejana
    for j in range(5): o.r(8-j,12+j,j+1,1,"m3" if dia else "s1"); o.r(9,12+j,j+1,1,"m1" if dia else "s0")
    o.r(4,16,16,1,"m2" if dia else "s0"); o.r(11,3,2,15,"w2"); o.r(11,3,1,15,"w3"); o.r(0,18,24,3,"w3"); o.r(0,18,24,1,"w4"); o.r(0,21,24,1,"k")
    return o
def botella(o,x,y,c,cl,alto=8):
    o.r(x,y-alto,2,3,c); o.px(x,y-alto,"w4"); o.px(x+1,y-alto,"w4"); o.r(x-1,y-alto+3,4,alto-3,c); o.r(x-1,y-alto+3,1,alto-4,cl); o.px(x+2,y-1,"k")
def jarra(o,x,y):
    o.r(x,y-5,5,5,"w3"); o.r(x,y-5,1,5,"w4"); o.r(x+4,y-5,1,5,"w2"); o.r(x,y-3,5,1,"s2"); o.r(x,y-6,5,1,"l2"); o.px(x+1,y-7,"l2"); o.px(x+3,y-7,"l1"); o.px(x+5,y-4,"w2"); o.px(x+6,y-3,"w2"); o.px(x+5,y-2,"w2")
def copa(o,x,y): o.r(x,y-5,4,2,"g1"); o.px(x,y-5,"g2"); o.r(x+1,y-3,2,2,"g0"); o.r(x,y-1,4,1,"g0")
def anfora(pal):
    o=L(16,24,pal)
    for y,rx in zip(range(6,23),[3,3,4,5,6,6,6,6,6,5,5,4,4,3,3,2,2]):
        o.r(8-rx,y,rx*2,1,"sk1"); o.r(8+rx-3 if rx>3 else 8+rx-1,y,3 if rx>3 else 1,1,"sk0"); o.r(8-rx+1,y,2 if rx>3 else 1,1,"sk2")
    o.r(6,3,4,3,"sk0"); o.r(6,3,1,3,"sk1"); o.r(4,1,8,2,"sk1"); o.r(4,1,8,1,"sk2"); o.r(6,2,5,1,"k")
    for x in(3,12): o.r(x,4,1,4,"sk0"); o.px(x+(1 if x==3 else -1),3,"sk0")
    o.r(2,12,12,3,"a1"); o.r(2,12,3,3,"a2"); o.r(11,12,3,3,"a0")
    for x in range(3,13,3): o.px(x,13,"g1")
    o.contorno(); return o
def barril(pal):
    o=L(20,26,pal)
    for y in range(5,25):
        b=1 if 9<y<21 else 0; x0,x1=2-b,18+b
        for x in range(x0,x1):
            t=(x-x0)/(x1-x0); o.px(x,y,"w2" if t<.08 else "w4" if t<.28 and t>.14 else "w3" if t<.62 else "w2" if t<.88 else "w1")
        for x in(6,10,14): o.px(x,y,"w1" if x>10 else "w2")
        if y in(9,10,19,20): 
            for x in range(x0,x1): o.px(x,y,("s2" if x<x0+6 else "s1" if x<x0+12 else "s0") if y in(9,19) else "s0")
    o.elipse(9.5,5,7.6,3.4,"w3"); o.elipse(9.5,5,5.8,2.2,"w4"); o.r(5,5,9,1,"w3"); o.r(7,3,6,1,"w3"); o.r(13,5,2,1,"w2")
    o.contorno(); return o
def mesa(pal):
    o=L(48,36,pal)
    o.r(20,20,8,12,"w1"); o.r(20,20,3,12,"w2"); o.r(13,30,22,3,"w1"); o.r(13,30,22,1,"w2")
    o.elipse(23.5,15,21.5,9.6,"w1"); o.elipse(23.5,13,21.5,9.6,"w3"); o.elipse(23.5,12.4,20,8.4,"w4"); 
    for y in(8,12,16): o.r(8 if y!=12 else 5,y,31 if y!=12 else 37,1,"w3")
    o.contorno()
    return o
def taburete(pal):
    o=L(16,18,pal)
    for x in(3,11): o.r(x,8,2,8,"w1")
    o.r(3,12,10,1,"w1"); o.elipse(7.5,7,6,3.6,"w1"); o.elipse(7.5,5.6,6,3.4,"a1"); o.r(4,4,6,1,"a2"); o.r(3,7,10,1,"a0")
    o.contorno(); return o
def barra(pal,w=112):
    o=L(w,38,pal); Y=8
    o.r(0,Y,w,30,"k"); o.r(1,Y+1,w-2,8,"w4"); o.r(1,Y+1,w-2,1,"g2"); o.r(1,Y+5,w-2,1,"w3"); o.r(1,Y+8,w-2,2,"w3"); o.r(1,Y+10,w-2,1,"w1")
    for x in(18,49,77): o.r(x,Y+3,12,1,"w3")
    o.r(1,Y+11,w-2,18,"w2")
    for x in range(2,w-4,22):
        o.r(x+1,Y+12,18,14,"k"); o.r(x+2,Y+13,16,12,"w2"); o.r(x+2,Y+13,16,1,"w1"); o.r(x+2,Y+24,16,1,"w3")
        # ojo protector tallado
        o.txt(x+5,Y+15,["..ggggg...",".g.kkk.gg.","g.kGAkk..g",".g.kkk.g..","..ggggg...","...g..g...","..gg...gg."],{"g":"g1","k":"k","G":"g2","A":"a2"})
        o.r(x+20,Y+11,1,16,"w1"); o.r(x-1,Y+11,1,16,"w3")
    o.r(1,Y+26,w-2,3,"w1"); o.r(1,Y+26,w-2,1,"w3")
    jarra(o,12,Y+5); jarra(o,20,Y+7); copa(o,62,Y+5); botella(o,90,Y+6,"a1","a2",9); botella(o,96,Y+7,"g0","g1",7)
    return o
def estante(pal,w=72):
    o=L(w,24,pal)
    for y in(10,21):
        o.r(0,y,w,3,"w2"); o.r(0,y,w,1,"w4"); o.r(0,y+2,w,1,"k")
    R=random.Random(9); x=3; k=0
    for y in(10,21):
        x=3
        while x<w-6:
            t=R.randrange(5)
            if abs(x-w//2)<9 and y==10: x+=3; continue
            if t<3: botella(o,x+1,y,*[("a1","a2"),("g0","g1"),("h1","h2")][t],R.choice([7,8])); x+=6
            elif t==3: copa(o,x,y); x+=7
            else: o.r(x,y-5,6,5,"sk1"); o.r(x,y-5,1,5,"sk2"); o.r(x+5,y-5,1,5,"sk0"); o.r(x+1,y-6,4,1,"sk0"); x+=9
    # figurilla de un dios
    c=w//2-4
    o.txt(c,0,["...GG...","..gGGg..","...gg...","..gkkg..",".gGggGg.",".g.Gg.g.","...Gg...","..gGgg..","..gGgg..",".gggggg."],{"g":"g1","G":"g2","k":"k"})
    return o
def tapiz(pal):
    o=L(24,28,pal); o.r(0,1,24,2,"g0"); o.r(0,1,24,1,"g1"); o.r(2,3,20,19,"a1"); o.r(2,3,2,19,"a2"); o.r(20,3,2,19,"a0")
    o.r(4,4,16,1,"g1"); o.r(4,20,16,1,"g1")
    for x in range(2,22): 
        h=3-abs((x-2)%5-2); o.r(x,22,1,h+1,"g0" if (x-2)%5==2 else "a0")
    # sol alado
    o.elipse(11.5,11,3.4,3.4,"g1"); o.r(10,9,3,2,"g2")
    for i in range(4): 
        for s,x in((-1,7-i),(1,16+i)): o.r(x,9+i//2,1,4-i//2,"l2" if i%2 else "l1")
    
    for i in range(3): o.r(11-i*3-(i>0),16+(i==0),2,2,"g1"); o.r(11+i*3+(i>0),16+(i==0),2,2,"g1")
    return o
def alfombra(pal,w=80,h=48):
    o=L(w,h,pal); o.r(2,0,w-4,h,"a0"); o.r(4,2,w-8,h-4,"a1"); o.r(6,4,w-12,h-8,"g0"); o.r(7,5,w-14,h-10,"a0")
    for y in range(1,h,3): o.r(0,y,2,1,"g1"); o.r(w-2,y,2,1,"g1")
    for x in range(10,w-10,8):
        for y in(8,h-9): o.px(x,y,"g1"); o.r(x-1,y+1,3,1,"g0"); 
    cx,cy=w//2,h//2
    for j in range(-12,13):
        n=(12-abs(j))*2; o.r(cx-n,cy+j,n*2,1,"g0" if abs(j)>10 or n<4 else "a1")
        if n>4: o.r(cx-n,cy+j,2,1,"g0"); o.r(cx+n-2,cy+j,2,1,"g0")
    o.elipse(cx-.5,cy,6,6,"g0"); o.elipse(cx-.5,cy,4,4,"g1")
    for a in range(8): o.px(cx-.5+math.cos(a*math.pi/4)*8.5,cy+math.sin(a*math.pi/4)*8.5,"g1")
    return o
def lampara(pal,f):
    """Lámpara de aceite colgante, 4 cuadros."""
    o=L(16,22,pal)
    for y in range(0,9,2): o.px(7,y,"g0"); o.px(8,y+1,"g0")
    o.r(4,14,8,4,"g0"); o.r(3,13,10,2,"g1"); o.r(5,18,6,1,"g0"); o.px(4,13,"g2"); o.r(4,9,1,4,"g0"); o.r(11,9,1,4,"g0"); o.r(5,8,6,1,"g0")
    o.contorno()
    d=[0,1,0,-1][f]; o.r(6,10,4,3,"g1"); o.r(7,9-(f%2),2,4,"g2"); o.px(7+(d>0),8-(f==1),"g1"); o.r(7,11,2,2,"l2")
    return o
def tabernero(pal):
    from campesino import cuadro
    q=dict(pal); q.update(h0=pal["s0"],h1=pal["s1"],h2=pal["s2"],a0=pal["g0"],a1=pal["g0"],a2=pal["g1"],l2=pal["a2"],l1=pal["a1"],l0=pal["a0"])
    out=[]
    for f in range(4):
        o=cuadro(q,"abajo",0,f); c=int(f>1)
        o.r(8,15+c,7,1,"h1"); o.r(7,16+c,9,2,"h1"); o.r(8,18+c,7,1,"h0"); o.r(10,16+c,3,1,"sk0"); o.r(9,19+c,4,1,"h0"); o.px(9,15+c,"k"); o.px(13,15+c,"k")
        out.append(o)
    return out
