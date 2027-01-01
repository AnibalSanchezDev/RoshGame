"""La tabernera: delantal, brazos fuertes y libreta con los nombres en blanco. Cuadros de 64x48, pies en (32,45).
La barra la tapa desde y=36, así que todo lo importante ocurre por encima."""
import os,json
from enemigos import L,R_,kf,sin,cos,pi,TAU,fase
from PIL import Image
W,H=64,48; VOZ=(0,1,2,1,0,2,1,0,1,2,2,1,0,1,0,0)
CAB=["....OoO......","...OOooo.....","...BAAAa.....","..OOooooo....",".OOoooooooo..","OOooTooooooq.","OoooTLooooooq","ooTLLLLLooooq","ooLLLLLLLLooq","ooLLLLLLLLSoq","qSLLLLLLLLSsq",".qLLLLLLLSSq.","..SLLLLLSSs..","...sSSSSs...."]
COL={"O":"s2","o":"s1","q":"s0","T":"l1","L":"sk2","S":"sk1","s":"sk0","B":"a2","A":"a1","a":"a0"}
def tabernera(acc,u):
    o=L(W,H); p=u*TAU; ha=VOZ[int(u*16+.01)%16] if acc=="hablar" else 0; ve=acc=="vender"
    cr=.5-.5*cos(p); inc=0; lib=0; cierra=acc=="quieto" and .78<u<.86; mira=acc=="quieto" and .3<u<.7
    mano=(23.5,35); codo=(14.5,31+cr*.4); saca=0; ofrece=0
    if acc=="hablar":
        inc=sin(p)*.9; cr=.4+.3*ha*.5; g=.5-.5*cos(p*2)
        codo=(14,31); mano=(12-3*g,29-6*g); lib=sin(p)*.6
    if ve:
        cr=kf(u,(0,0),(.16,3,"f"),(.3,2.5),(.42,-1,"f"),(.55,0),(1,0)); inc=kf(u,(0,0),(.16,-2),(.42,1),(.8,1),(1,0))
        ofrece=kf(u,(.26,0),(.44,1,"f"),(.82,1),(1,0)); saca=.24<u<.9
        b=kf(u,(0,0),(.2,1),(.28,1),(.44,0,"f"),(1,0)); k=kf(u,(0,0),(.1,1),(.86,1),(1,0))
        codo=(14.5-.5*k,31); mano=(23.5-k*10.5,35+b*3*k-k*3-ofrece*6+(1 if .44<u<.5 else 0)); cierra=.5<u<.78; lib=kf(u,(0,0),(.5,1.5),(1,0))
    yt=24+R_(cr); hx=R_(32+inc); yh=11+R_(cr*1.15)
    # falda y pies
    q=L(W,H)
    for s in(27,33): q.r(s,42,4,3,"w1"); q.r(s,42,1,3,"w2")
    for j in range(10):
        w=7+j*.28
        for i in range(-R_(w),R_(w)): q.px(32+i,34+j-(j<3)*0,"h2" if i<-w*.6 else "h1" if i<w*.5 else "h0")
    o.sobre(q.contorno())
    # torso ancho, blusa de vino
    q=L(W,H)
    for j in range(37-yt):
        w=[7,8.6,9,9,8.6,8,7.6,7.2,7][min(j,8)]
        for i in range(-R_(w),R_(w)): q.px(32+i+(inc*.5 if j<6 else 0),yt+j,"h2" if i<-w*.5 else "h1" if i<w*.55 else "h0")
    q.r(hx-2,yt,4,2,"sk1"); q.r(hx-1,yt+2,2,1,"sk0")
    q.contorno()
    # delantal
    for s in(-5,4): q.r(32+s+inc*.5,yt,1,4,"l1")
    q.r(27+inc*.4,yt+4,10,39-yt-4,"l1"); q.r(27+inc*.4,yt+4,4,39-yt-4,"l2"); q.r(36+inc*.4,yt+4,1,39-yt-4,"l0"); q.r(25,35,14,8,"l1"); q.r(25,35,5,8,"l2"); q.r(37,35,2,8,"l0")
    q.r(25,34,14,1,"a1"); q.r(25,34,5,1,"a2"); q.r(29,37,6,1,"l0")
    o.sobre(q)
    def brazo(ho,co,ma,claro):
        a,b,c=("sk2","sk1","sk0") if claro else ("sk1","sk1","sk0")
        q=L(W,H); n=14
        for k in range(n+1): # brazo y antebrazo gruesos
            t=k/n; x=ho[0]+(co[0]-ho[0])*t; y=ho[1]+(co[1]-ho[1])*t; q.elipse(x,y,2.9,2.7,b)
        for k in range(n+1):
            t=k/n; x=co[0]+(ma[0]-co[0])*t; y=co[1]+(ma[1]-co[1])*t; r=2.7-t*.9; q.elipse(x,y,r,r,b)
        q.elipse(ma[0],ma[1],2.2,2,b); q.contorno()
        q.elipse(co[0]*.5+ho[0]*.5-.8,co[1]*.5+ho[1]*.5-.3,1.5,1.5,a); q.r(ma[0]-1,ma[1]-2,2,1,a); q.r(co[0]-1,co[1]+2,3,1,c)
        o.sobre(q); q=L(W,H); q.elipse(ho[0],ho[1],3.3,2.8,"h2" if claro else "h1"); q.contorno(); q.r(ho[0]-2,ho[1]+2,5,1,"l1"); o.sobre(q)
    # brazo derecho con la libreta abierta
    m=(41,31+cr*.5-lib); brazo((40+inc*.5,yt+3),(44.5,min(yt+6,30)),m,False)
    q=L(W,H); x,y=R_(m[0]-4),R_(m[1]-6)
    q.r(x-1,y-1,13,9,"g0"); q.r(x,y-1,5,8,"l2"); q.r(x+6,y-1,5,8,"l1"); q.r(x+5,y-1,1,9,"l0"); q.contorno()
    for k in(1,3,5): q.r(x+1,y+k-0,3,1,"l1"); q.r(x+7,y+k,3,1,"l0") # renglones sin nombre
    q.r(x+2,y+6,3,3,"sk1"); q.r(x+2,y+6,2,1,"sk2"); o.sobre(q)
    # cabeza
    q=L(W,H)
    for j,f in enumerate(CAB):
        for i,c in enumerate(f):
            if c!=".": q.px(hx-6+i,yh+j,COL[c])
    q.contorno(); q.r(hx+1,yh,6,1,"g1"); q.px(hx+7,yh,"k"); q.r(hx+1,yh+1,1,1,"g0") # lápiz en el moño
    yo=yh+9
    for i,x in enumerate((hx-3,hx+1)):
        if cierra: q.r(x-(i==0),yo+1,2,1,"k")
        else: q.r(x+mira,yo,1,2,"k")
        q.r(x-(i==0),yo-2,2,1,"s1")
    q.px(hx-4,yo+2,"sk1"); q.px(hx+3,yo+2,"sk0")
    yb=yh+12
    if ha: q.r(hx-2,yb-1,3,ha,"h0")
    elif ve and u>.42 and u<.85: q.r(hx-3,yb-1,4,1,"h0"); q.r(hx-2,yb,2,1,"l2")
    else: q.r(hx-2,yb-(0),3,1,"sk0")
    for x in(hx-6,hx+5): q.px(x,yh+11,"g2" if x<hx else "g1")
    o.sobre(q)
    # brazo izquierdo: en la cadera, hablando o sacando un frasco
    if saca:
        q=L(W,H); x,y=R_(mano[0]-2),R_(mano[1]-10); q.r(x+1,y,3,2,"w3"); q.r(x+1,y+2,3,1,"a0"); q.r(x-1,y+3,7,6,"a1"); q.r(x,y+3,2,5,"a2"); q.r(x+4,y+4,2,5,"a0"); q.px(x,y+4,"l2"); o.sobre(q.contorno())
    brazo((23+inc*.5,yt+3),codo,mano,True)
    if ve and .46<u<.84:
        k=(u-.46)/.38
        for i in range(5):
            a=i*TAU/5+.6; r=5+k*5; x,y=mano[0]+.5+cos(a)*r,mano[1]-5+sin(a)*r
            if (i+int(k*9))%3: o.px(x,y,"g2"); (o.px(x+1,y,"g1"),o.px(x-1,y,"g1"),o.px(x,y+1,"g1"),o.px(x,y-1,"g1")) if k<.45 else 0
    return o
AC=[("quieto",16,120,1),("hablar",16,95,1),("vender",24,75,0)]
if __name__=="__main__":
    d="../vecinos"; os.makedirs(d+"/tiras",exist_ok=True); r=Image.new("RGBA",(W*24,H*3)); js=[]
    for j,(a,k,ms,b) in enumerate(AC):
        im=Image.new("RGBA",(W*k,H))
        for f in range(k): im.paste(tabernera(a,fase(f,k,b)).img(),(f*W,0))
        im.save(f"{d}/tiras/tabernera_{a}.png",optimize=True); r.paste(im,(0,j*H)); js.append({"nombre":a,"archivo":f"tiras/tabernera_{a}.png","fila":j,"cuadros":k,"ms":ms,"fps":round(1000/ms,1),"bucle":bool(b)})
    r.save(d+"/tabernera.png",optimize=True); json.dump({"tabernera":{"cuadro":[W,H],"pies":[32,45],"animaciones":js}},open(d+"/animaciones.json","w"),indent=1,ensure_ascii=False)
