# Etilio y Posfacio en la taberna

Cuadros de 112×112, de frente, apoyados en el suelo en el punto (56,108). Etilio incluye su mesa y su taburete; Posfacio, su banco y su báculo.

| Animación | Quién | Para qué |
|---|---|---|
| quieto | los dos | en bucle |
| hablar | los dos | en bucle mientras sale su diálogo |
| beber | Etilio | gesto suelto: la jarra está vacía |
| saludar, reir | Posfacio | gestos sueltos |
| elegido | los dos | al jurarle; después vuelve a quieto |

`animaciones.json` tiene cuadros y tiempos. `tiras/` tiene una animación por PNG. `etilio.png` y `posfacio.png` llevan todas, una por fila. Se regeneran con `python3 dioses.py` desde `fuente/`.
