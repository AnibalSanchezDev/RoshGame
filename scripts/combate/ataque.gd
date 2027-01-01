class_name Ataque
extends Resource
## Un movimiento del arma. Los tiempos van en segundos y las distancias en píxeles.

@export var golpe: Golpe
## Si tiene proyectil, lo lanza hacia donde se apunta en vez de golpear de cerca.
@export var proyectil: PackedScene
## Animación del nodo Efecto. Si es un giro, no depende de hacia dónde se mira.
@export var animacion: StringName
@export var giro := false
@export var preparacion := 0.06
@export var activo := 0.12
@export var recuperacion := 0.14
## Impulso hacia delante al golpear.
@export var avance := 60.0
## Distancia del cuerpo al centro del golpe, y su radio.
@export var alcance := 16.0
@export var radio := 14.0


func duracion() -> float:
	return preparacion + activo + recuperacion
