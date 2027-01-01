# RoshGame

Rogue lite en pixel art visto desde arriba, hecho con **Godot 4.8** (versión normal, sin .NET).

Lo decidido está en las [notas](notas/inicio.md). El piloto va por el tercer paso: con los poderes de Etilio y Posfacio se pelea en la plaza contra tres rondas de vecinos sin memoria y contra el pregonero, el primer jefe.

## Abrirlo

1. Abre Godot y pulsa **Importar**.
2. Elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** para jugar. Con **F8** se cierra.

| Acción | Teclado y ratón | Mando de Xbox |
|---|---|---|
| Moverse | WASD o flechas | Stick izquierdo o cruceta |
| Atacar | J o clic izquierdo | X |
| Esquivar | Espacio o K | A |
| Primer poder | Q o U | Y |
| Segundo poder | E o I | B |
| Apuntar, en modo libre | Ratón | Stick derecho |

Teclas para probar: **1** cambia de dios, **2** cambia la forma de apuntar, **3** saca un bastón para golpes de cerca y **4** va de la sala de pruebas a la plaza y vuelve. En la plaza, **5** salta a la ronda siguiente.

Los poderes gastan energía (la barra naranja), que se gana acertando con el arma, y además tardan un rato en recargarse.

## Ajustar cómo se siente

No hace falta tocar código: abre el archivo en Godot y cambia los valores en el Inspector.

- **Personaje:** `escenas/jugador/jugador.tscn`. Velocidad, distancia de la esquiva y tiempo sin recibir daño.
- **Armas:** `datos/armas/`. Daño, empuje y duración de cada ataque. El vuelo de la jarra está en `escenas/armas/jarra.tscn`.
- **Poderes:** `datos/poderes/`. Energía que gastan, recarga, duración y cuántos vecinos aparecen.
- **Dioses:** `datos/dioses/`. Qué arma y qué dos poderes da cada uno.
- **Enemigos y jefe:** `escenas/enemigos/`. Velocidad, aviso y duración de cada ataque en el nodo principal, y la vida en el nodo `Vida`.
- **Rondas de la plaza:** la lista `RONDAS`, al principio de `scripts/salas/plaza.gd`.
- **Estafermo:** `escenas/entrenamiento/estafermo.tscn`. Cuánto avisa antes de girar.

## Cómo se crea un poder

1. Duplica un archivo de `datos/poderes/` y cámbiale el nombre, el icono, el coste y la recarga.
2. En **Accion**, elige qué hace: lanzar un proyectil, llamar vecinos, dejar una zona en el suelo o repetir lo último.
3. Añádelo a un dios en `datos/dioses/`.

Solo hace falta código nuevo, en `scripts/acciones/`, si el poder hace algo que todavía no existe.

## Cambiar los dibujos de un enemigo

Sustituye el PNG en `arte/enemigos/tiras/` por otro con el mismo nombre y el mismo tamaño. Si cambia el número de cuadros o la velocidad, ajústalo en su archivo de `arte/enemigos/animaciones/`, que se abre en Godot.

## Carpetas

| Carpeta | Qué hay |
|---|---|
| `arte/` | Dibujos en PNG |
| `datos/` | Armas, poderes y dioses |
| `escenas/` | El jugador, los enemigos, las salas, los muebles y los muñecos |
| `fuentes/` | Letra Silkscreen, con licencia libre OFL |
| `notas/` | Decisiones e ideas |
| `scripts/` | El código |
| `tests/` | Pruebas automáticas |

## Pasar las pruebas

Con el proyecto ya importado en Godot:

```
godot --headless --fixed-fps 60 --path . --script tests/prueba_combate.gd
godot --headless --fixed-fps 60 --path . --script tests/prueba_enemigos.gd
```
