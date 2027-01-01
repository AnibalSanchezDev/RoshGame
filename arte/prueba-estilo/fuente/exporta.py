"""python3 exporta.py  -> ../<direccion>/*.png, paleta .gpl y vista previa"""
import json, os
from PIL import Image
from escena import *
def tira(cs,col):
    w,h=cs[0].w,cs[0].h; t=Image.new("RGBA",(w*col,h*-(-len(cs)//col)))
    for i,c in enumerate(cs): t.paste(c.img(),(i%col*w,i//col*h))
    return t
sala=None
for n,p in PALETAS.items():
    d=f"../{n}"; os.makedirs(d,exist_ok=True); g=lambda i,k: i.save(f"{d}/{k}.png",optimize=True)
    g(campesino.hoja(p).img(),"campesino"); g(tira(bar.tabernero(p),4),"tabernero")
    cs=[campo.cuadro(p,f) for f in range(12)]; g(tira(cs,4),"campo"); g(tira([brillo(c) for c in cs],4),"campo_brillo")
    ls=[bar.lampara(p,f) for f in range(4)]; g(tira(ls,4),"lampara"); g(tira([brillo(c) for c in ls],4),"lampara_brillo")
    g(fondo(p).img(),"fondo"); g(luz(n),"luz"); g(campo.grieta(p).img(),"grieta")
    for k,v in (("pared",bar.pared(p,W)),("suelo",bar.suelo(p,W,H)),("viga",bar.viga(p)),("estante",bar.estante(p)),("tapiz",bar.tapiz(p)),("ventana",bar.ventana(p,n=="arena")),("alfombra",bar.alfombra(p))): g(v.img(),k)
    for k,s,*_ in muebles(p): g(s.img(),k)
    sala=[[k,x,y,b,c] for k,_,x,y,b,c in muebles(p)]
    open(f"{d}/paleta.gpl","w").write(f"GIMP Palette\nName: RoshGame {n}\nColumns: 8\n#\n"+"".join("%3d %3d %3d\t%s\n"%(*rgb(v),k) for k,v in p.items()))
    monta(n).resize((W*4,H*4),0).convert("RGB").save(f"../vista-{n}.png",optimize=True)
json.dump({"muebles":sala,"campo":[*CAMPO,campo_y],"paletas":PALETAS},open("../sala.json","w"))
