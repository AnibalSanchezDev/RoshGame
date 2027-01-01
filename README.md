# RoshGame

Rogue lite en pixel art visto desde arriba, hecho con **Godot 4.8** (versión normal, sin .NET).

De momento solo hay una sala de pruebas con un personaje que se mueve. Los dibujos son provisionales.

## Abrirlo

1. Abre Godot y pulsa **Importar**.
2. Elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** para jugar.

Se maneja con **WASD**, las **flechas** o un **mando**. Con **F8** se cierra el juego.

## Carpetas

| Carpeta | Qué hay |
|---|---|
| `arte/` | Dibujos en PNG. El personaje usa cuadros de 16×24 y el suelo, de 16×16. |
| `escenas/` | La sala, el personaje y las baldosas. |
| `scripts/` | El código. |
| `tests/` | Pruebas automáticas. |

## Pasar las pruebas

```
godot --headless --path . --script tests/prueba_movimiento.gd
```
