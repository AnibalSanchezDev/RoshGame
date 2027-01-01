# RoshGame

Rogue lite en pixel art visto desde arriba, hecho con **Godot 4.8** (versión normal, sin .NET).

Lo decidido está en las [notas](notas/inicio.md). El piloto va por el primer paso: moverse, esquivar y atacar en una sala de pruebas.

## Abrirlo

1. Abre Godot y pulsa **Importar**.
2. Elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** para jugar. Con **F8** se cierra.

| Acción | Teclado y ratón | Mando de Xbox |
|---|---|---|
| Moverse | WASD o flechas | Stick izquierdo o cruceta |
| Atacar | J o clic izquierdo | X |
| Esquivar | Espacio o K | A |
| Apuntar, en modo libre | Ratón | Stick derecho |

Solo en la sala de pruebas: **1** cambia entre la jarra y el bastón, y **2** cambia la forma de apuntar.

## Ajustar cómo se siente

No hace falta tocar código: abre el archivo en Godot y cambia los valores en el Inspector.

- **Personaje:** `escenas/jugador/jugador.tscn`. Velocidad, distancia de la esquiva y tiempo sin recibir daño.
- **Armas:** `datos/armas/`. Daño, empuje y duración de cada ataque. El vuelo de la jarra está en `escenas/armas/jarra.tscn`.
- **Estafermo:** `escenas/entrenamiento/estafermo.tscn`. Cuánto avisa antes de girar.

## Carpetas

| Carpeta | Qué hay |
|---|---|
| `arte/` | Dibujos en PNG |
| `datos/` | Armas y, más adelante, poderes y dioses |
| `escenas/` | El jugador, las salas, los muebles y los muñecos |
| `fuentes/` | Letra Silkscreen, con licencia libre OFL |
| `notas/` | Decisiones e ideas |
| `scripts/` | El código |
| `tests/` | Pruebas automáticas |

## Pasar las pruebas

Con el proyecto ya importado en Godot:

```
godot --headless --fixed-fps 60 --path . --script tests/prueba_combate.gd
```
