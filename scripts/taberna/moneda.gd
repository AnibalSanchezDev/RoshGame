class_name Moneda
extends Node2D
## Salta al despertar un vecino y luego va sola hacia el jugador.

signal cogida

const SALTO := 0.45

@onready var sprite: AnimatedSprite2D = $Sprite

var jugador: Jugador
var _tiempo := 0.0
var _salida := Vector2.ZERO
var _rapidez := 40.0


func _ready() -> void:
	_salida = Vector2.from_angle(randf() * TAU) * randf_range(20.0, 55.0)
	sprite.frame = randi() % 4


func _physics_process(delta: float) -> void:
	_tiempo += delta
	if _tiempo < SALTO:
		position += _salida * delta
		sprite.position.y = -4.0 - sin(_tiempo / SALTO * PI) * 14.0
		return
	_rapidez += 420.0 * delta
	position = position.move_toward(jugador.position, _rapidez * delta)
	if position.distance_to(jugador.position) < 6.0:
		cogida.emit()
		queue_free()
