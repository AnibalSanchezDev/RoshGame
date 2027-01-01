class_name Ataque
extends Resource
## Un movimiento del arma. Los tiempos van en segundos y las distancias en píxeles.

@export var preparacion := 0.06
@export var activo := 0.12
@export var recuperacion := 0.14
## Energía que da cada golpe acertado.
@export var energia := 8.0

@export_group("A distancia o invocando")
## Si tiene una acción, la lanza hacia donde se apunta en vez de golpear de cerca.
@export var accion: Accion
## Dibujo que se ve en la mano mientras ataca.
@export var en_mano: Texture2D
## Las invocaciones salen hacia el frente, sin usar la opción de apuntado.
@export var siempre_al_frente := false

@export_group("De cerca")
@export var golpe: Golpe
## Animación del dibujo. Si es un giro, no depende de hacia dónde se mira.
@export var animacion: StringName
@export var giro := false
## Impulso hacia delante al golpear.
@export var avance := 60.0
## Distancia del cuerpo al centro del golpe, y su radio.
@export var alcance := 16.0
@export var radio := 14.0


func potenciado(veces: float) -> Ataque:
	var copia: Ataque = duplicate()
	if golpe:
		copia.golpe = golpe.potenciado(veces)
	if accion:
		copia.accion = accion.potenciada(veces)
	return copia


func duracion() -> float:
	return preparacion + activo + recuperacion
