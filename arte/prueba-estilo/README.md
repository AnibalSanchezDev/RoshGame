# Prueba de estilo: Noche de presagio

Dibujos de la dirección de color elegida en la [decisión 33](../../notas/decisiones/0033-noche-de-presagio.md). Todavía no están montados en el juego.

- `presagio/`: los PNG a tamaño real, editables en Pixelorama, y `paleta.gpl` para importar los 32 colores.
- `campesino.png`: cuadros de 24×32. Filas: quieto (abajo, lado, arriba; 4 cuadros) y andar (abajo, lado, arriba; 6 cuadros).
- `campo.png`: 12 cuadros de 112×112. `campo_brillo.png` es solo lo que brilla y va por encima de la luz.
- `luz.png`: capa de luz que multiplica la escena.
- `vista-presagio.png`: la sala completa ampliada cuatro veces.
- `fuente/`: el código que genera los dibujos. `python3 exporta.py` los rehace y **sobrescribe los PNG**, así que no lo ejecutes si los has retocado a mano. Las paletas de las otras dos direcciones siguen en `base.py`.

Propuestas de Claude pendientes de aprobar: sala visible de 320×180, suelos sobre rejilla de 16×16, personajes en cuadros de 24×32 y rojo fuerte reservado para la magia oscura.
