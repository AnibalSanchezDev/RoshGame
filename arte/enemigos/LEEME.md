# Enemigos de la demo, versión 2

- `tiras/<personaje>_<animación>.png`: una fila de cuadros por animación. Son las que conviene usar en Godot.
- `farolillo`, `estela`, `estallido`, `fuego`, `apagado`, `anillo_ritmo`: efectos sueltos, en una fila.
- `animaciones.json`: archivo, tamaño de cuadro, número de cuadros, fila, fps, bucle, apoyo de los pies y cuadro del golpe.

Los cuadros se cuentan desde 0 y las posiciones desde la esquina de arriba a la izquierda. Todos miran de frente.

| Personaje | Cuadro | Pies |
|---|---|---|
| Danzante, farolero, tamborilera | 64×48 | (32, 45) |
| Pregonero | 144×112 | (72, 108) |

## Cuándo sale cada golpe

- **Danzante:** `reverencia` es el aviso. `giro` daña en todos sus cuadros y se repite mientras cruza. `freno` si no choca, `mareo` si choca.
- **Farolero:** en `lanzar`, el aviso son los cuadros 0 a 8 y el farolillo sale en el 10, a (+22, −7) de los pies.
- **Farolillo:** `farolillo` gira en bucle durante el vuelo. Suelta una `estela` cada 34 ms. Al caer, `estallido`, después `fuego` en bucle y al final `apagado`, los tres en el mismo punto del suelo.
- **Tamborilera:** en `tocar`, golpea en los cuadros 0 y 7. `anillo_ritmo` dura lo mismo, así que va a la par si empiezan juntos. `sin_ritmo` es su mareo.
- **Pregonero, campana:** en `campana`, el aviso son los cuadros 0 a 9 y la onda sale en el 11. La onda la dibuja `scripts/enemigos/onda.gd`.
- **Pregonero, embestida:** `preparar` es el aviso, `embestida` daña en bucle y `freno` la remata.
- **Todos:** `golpeado` al recibir un golpe, `despertar` una vez al vencerlos y después `despierto` en bucle.
