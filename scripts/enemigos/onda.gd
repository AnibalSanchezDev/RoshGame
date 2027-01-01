class_name Onda
extends Node2D
## Onda de la campana: un anillo que crece y golpea, con huecos por donde pasar.

const COLOR := Color("fa1846")
const BRILLO := Color("ff94a0")
const GROSOR := 6.0
## El suelo se ve inclinado, así que el anillo es más ancho que alto.
const APLASTADO := 0.6

@export var velocidad := 78.0
@export var radio_maximo := 290.0
@export var huecos := 2
@export var ancho_hueco := 1.0

var golpe: Golpe
var radio := 12.0
## Ángulo del centro del primer hueco.
var giro := 0.0
var _ha_dado := false


func _physics_process(delta: float) -> void:
	radio += velocidad * delta
	queue_redraw()
	if radio >= radio_maximo:
		queue_free()
		return
	var jugador := get_tree().get_first_node_in_group("jugador") as Jugador
	if jugador == null or _ha_dado:
		return
	var relativo := jugador.global_position - global_position
	relativo.y /= APLASTADO
	if absf(relativo.length() - radio) < GROSOR and not en_hueco(relativo.angle()):
		_ha_dado = jugador.vida.recibir(golpe, global_position.direction_to(jugador.global_position))


func en_hueco(angulo: float) -> bool:
	for i in huecos:
		if absf(angle_difference(angulo, giro + TAU * i / huecos)) < ancho_hueco * 0.5:
			return true
	return false


func _draw() -> void:
	var puntos := int(radio * 3.2)
	var fuerza := clampf((radio_maximo - radio) / 50.0, 0.0, 1.0)
	for i in puntos:
		var angulo := TAU * i / puntos
		if en_hueco(angulo):
			continue
		var punto := Vector2(cos(angulo) * radio, sin(angulo) * radio * APLASTADO).round()
		draw_rect(Rect2(punto, Vector2(3, 3)), Color(COLOR, fuerza))
		if i % 3 == 0:
			draw_rect(Rect2(punto, Vector2(2, 1)), Color(BRILLO, fuerza))
