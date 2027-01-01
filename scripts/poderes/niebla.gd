class_name Niebla
extends Node2D
## Niebla de Resaca: marea a quien pilla dentro mientras dura.

## Cada cuánto vuelve a marear a los que siguen dentro.
const PULSO := 0.4

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var zona_golpe: ZonaGolpe = $ZonaGolpe

## Si tiene a quien seguir, va con él.
var seguir: Node2D

var _golpe: Golpe
var _queda := 4.0
var _pulso := 0.0


func preparar(golpe: Golpe, duracion: float) -> void:
	_golpe = golpe
	_queda = duracion


func _ready() -> void:
	sprite.modulate.a = 0.0


func _physics_process(delta: float) -> void:
	if is_instance_valid(seguir):
		position = seguir.position
	_queda -= delta
	_pulso -= delta
	sprite.modulate.a = move_toward(sprite.modulate.a, 0.6 if _queda > 0.0 else 0.0, 3.0 * delta)
	if _queda <= 0.0:
		zona_golpe.desactivar()
		if sprite.modulate.a <= 0.0:
			queue_free()
	elif _pulso <= 0.0:
		_pulso = PULSO
		zona_golpe.activar(_golpe)
