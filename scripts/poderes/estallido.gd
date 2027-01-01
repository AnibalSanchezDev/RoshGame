class_name Estallido
extends Node2D
## Traca de fiesta: golpea una vez a todo lo que tenga cerca.

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var zona_golpe: ZonaGolpe = $ZonaGolpe

var _golpe: Golpe
var _al_acertar: Callable


func preparar(golpe: Golpe, al_acertar: Callable) -> void:
	_golpe = golpe
	_al_acertar = al_acertar


func _ready() -> void:
	zona_golpe.acertado.connect(func(_zona: ZonaDano) -> void:
		if _al_acertar.is_valid():
			_al_acertar.call(_golpe, false))
	zona_golpe.activar(_golpe)
	sprite.play()
	get_tree().create_timer(0.12, false, true).timeout.connect(zona_golpe.desactivar)
	sprite.animation_finished.connect(queue_free)
