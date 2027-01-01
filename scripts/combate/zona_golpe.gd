class_name ZonaGolpe
extends Area2D
## Zona que golpea mientras está activa. A cada objetivo le da una sola vez.

signal acertado(zona: ZonaDano)

## Valor de las capas de física "dano_jugador" y "dano_enemigos".
const CAPA_JUGADOR := 4
const CAPA_ENEMIGOS := 8

## Desde dónde empuja. Si no se indica, desde el centro de esta zona.
@export var origen: Node2D
## La zona de daño de su propio dueño, para no golpearse a sí mismo.
@export var ignorar: ZonaDano

## De todo lo que detecta, a qué capas golpea. Cambia cuando alguien se marea.
var capas := 0xFFFFFFFF

var _golpe: Golpe
var _ya_golpeadas: Array[ZonaDano] = []


func activar(golpe: Golpe) -> void:
	_golpe = golpe
	_ya_golpeadas.clear()


func desactivar() -> void:
	_golpe = null


func esta_libre() -> bool:
	return _golpe == null


func _physics_process(_delta: float) -> void:
	if _golpe == null:
		return
	var desde := origen.global_position if origen else global_position
	for area in get_overlapping_areas():
		var zona := area as ZonaDano
		if zona == null or zona == ignorar or zona in _ya_golpeadas or not zona.collision_layer & capas:
			continue
		# Si lo ha esquivado no se apunta: le dará si sigue dentro al terminar.
		if zona.recibir(_golpe, desde):
			_ya_golpeadas.append(zona)
			acertado.emit(zona)
