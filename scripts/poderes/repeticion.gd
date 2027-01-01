class_name Repeticion
extends RefCounted
## Recuerda el último lanzamiento del jugador para poder repetirlo.

## Uno de los dos: un golpe de cerca, o una acción de un arma o un poder.
var ataque: Ataque
var accion: Accion
var origen: Vector2
var direccion: Vector2
## El dibujo del jugador en ese momento.
var textura: Texture2D
var volteado := false
