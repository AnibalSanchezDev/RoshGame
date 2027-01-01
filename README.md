# RoshGame

Rogue lite en pixel art visto desde arriba, hecho con **Godot 4.8** (versión normal, sin .NET).

Lo decidido está en las [notas](notas/inicio.md). El piloto ya tiene sus seis pasos: un tutorial corto la primera vez y después siempre la taberna, donde se jura a un dios y se sale a las calles del pueblo, un mapa distinto en cada partida con vecinos sin memoria, eventos que mejoran tus poderes y el pregonero al final.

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

La primera vez que se abre, un tutorial enseña a moverse, pegar, esquivar, jurar, usar los poderes y comprar. Se salta manteniendo **Esc** (o Start en el mando) y se repite con la tecla **5** en la taberna.

En la taberna, acércate y pulsa el botón de atacar. Etilio y Posfacio enseñan el arma y los dos poderes que dan antes de jurarles. La tabernera vende mejoras para siempre. La puerta de la derecha sale a las calles y la de la izquierda lleva a la sala de entrenamiento.

Los vecinos sueltan monedas de devoción al despertar. Si caes, te quedas con un tercio de las de esa partida. Si vences al pregonero, con tres cuartos. Las que ya tenías guardadas no se pierden nunca.

Teclas para probar, fuera de la taberna: **1** cambia de dios, **2** cambia la forma de apuntar, **3** saca un bastón para golpes de cerca y **4** vuelve a la taberna sin cobrar. En las calles, **5** lleva al jefe y **6** monta otro mapa.

Los poderes gastan energía (la barra naranja), que se gana acertando con el arma, y además tardan un rato en recargarse.

En cada mapa hay dos eventos, marcados en turquesa en el mapa pequeño. Acércate y pulsa el botón de atacar para elegir una mejora. Cada poder admite una por partida.

## Ajustar cómo se siente

No hace falta tocar código: abre el archivo en Godot y cambia los valores en el Inspector.

- **Personaje:** `escenas/jugador/jugador.tscn`. Velocidad, distancia de la esquiva y tiempo sin recibir daño.
- **Armas:** `datos/armas/`. Daño, empuje y duración de cada ataque. El vuelo de la jarra está en `escenas/armas/jarra.tscn`.
- **Poderes:** `datos/poderes/`. Energía que gastan, recarga, duración y cuántos vecinos aparecen.
- **Dioses:** `datos/dioses/`. Qué arma y qué dos poderes da cada uno.
- **Enemigos y jefe:** `escenas/enemigos/`. Velocidad, aviso y duración de cada ataque en el nodo principal, y la vida en el nodo `Vida`.
- **Mejoras:** `datos/mejoras/`. Qué poder cambian y qué hace a partir de ahí.
- **Eventos:** `escenas/eventos/`. Cuántas mejoras ofrecen, cuánta vida cuestan y si hay que pelear antes.
- **Mapa:** `datos/zonas/calles_del_pueblo.tres`. Cuántas calles hay, cuáles pueden salir y qué enemigos tocan según la dificultad. Para repetir siempre el mismo mapa, pon un número en **Semilla**, en `escenas/salas/partida.tscn`.
- **Taberna:** `datos/taberna/`. Qué vende la tabernera, a qué precio y cuánto suma cada nivel.
- **Monedas:** cuántas suelta cada enemigo está en **Monedas**, en su escena de `escenas/enemigos/`. La parte que se conserva está arriba de `scripts/taberna/progreso.gd`.
- **Tutorial:** los textos y el orden están en `scripts/tutorial/practica.gd` y, los de la taberna, arriba de `scripts/taberna/taberna.gd`. Los consejos de la primera partida, arriba de `scripts/mapa/partida.gd`.
- **Estafermo:** `escenas/entrenamiento/estafermo.tscn`. Cuánto avisa antes de girar.

## La partida guardada

El juego guarda solo, al comprar y al acabar cada partida. En Windows está en `%APPDATA%\Godot\app_userdata\RoshGame\progreso.cfg`. Para empezar de cero, cierra el juego y borra ese archivo. Se guardan las monedas, lo comprado, las victorias y por dónde va el tutorial, pero no una partida a medias.

## Cómo se crea un poder

1. Duplica un archivo de `datos/poderes/` y cámbiale el nombre, el icono, el coste y la recarga.
2. En **Accion**, elige qué hace: lanzar un proyectil, llamar vecinos, dejar una zona en el suelo o repetir lo último.
3. Añádelo a un dios en `datos/dioses/`.

Solo hace falta código nuevo, en `scripts/acciones/`, si el poder hace algo que todavía no existe.

## Cómo se crea una mejora

1. Duplica un archivo de `datos/mejoras/` y cámbiale el nombre, el texto y el icono.
2. En **Poder**, elige cuál mejora. En **Accion**, lo que hará a partir de ahora.
3. Añádela a la lista **Mejoras** de un dios, en `datos/dioses/`.

## Cómo se crea una calle

1. Duplica una escena de `escenas/calles/`, como `patio.tscn`, y cambia el fondo, la luz y los muebles.
2. Coloca los puntos de **Enemigos**, donde pueden salir, y el punto **Evento**.
3. Las puertas van en el borde del suelo. Una calle puede tener de una a cuatro, y las que no lleven a ningún sitio se tapian solas.
4. Añádela a la lista **Calles** de `datos/zonas/calles_del_pueblo.tres`.

## Cambiar los dibujos de un enemigo

Sustituye el PNG en `arte/enemigos/tiras/` por otro con el mismo nombre y el mismo tamaño. Si cambia el número de cuadros o la velocidad, ajústalo en su archivo de `arte/enemigos/animaciones/`, que se abre en Godot.

## Carpetas

| Carpeta | Qué hay |
|---|---|
| `arte/` | Dibujos en PNG |
| `datos/` | Armas, poderes, mejoras, dioses, zonas y lo que vende la taberna |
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
godot --headless --fixed-fps 60 --path . --script tests/prueba_mapa.gd
godot --headless --fixed-fps 60 --path . --script tests/prueba_mejoras.gd
godot --headless --fixed-fps 60 --path . --script tests/prueba_taberna.gd
godot --headless --fixed-fps 60 --path . --script tests/prueba_tutorial.gd
```
