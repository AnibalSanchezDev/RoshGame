# La tabernera

Cuadros de 64×48, de frente, pies en (32,45). Va detrás de la barra: el borde de la barra debe quedar en la fila 36 del cuadro o más abajo.

- `quieto` y `hablar`: en bucle.
- `vender`: gesto suelto. Saca un frasco de debajo de la barra y lo ofrece; después vuelve a `quieto`.

`animaciones.json` tiene cuadros y tiempos, `tiras/` una animación por PNG y `tabernera.png` todas, una por fila. Se regenera con `python3 tabernera.py` desde `fuente/`.
