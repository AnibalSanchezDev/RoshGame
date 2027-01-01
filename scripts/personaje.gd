extends CharacterBody2D
## Personaje que se mueve en ocho direcciones, visto desde arriba.

## Píxeles por segundo. Se puede cambiar en el Inspector.
@export var velocidad := 90.0

## Hacia dónde mira: "abajo", "arriba" o "lado".
var mirada := "abajo"

@onready var sprite: AnimatedSprite2D = $Sprite


func _physics_process(_delta: float) -> void:
	# get_vector ya limita la diagonal para que no sea más rápida.
	var direccion := Input.get_vector(
		"mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")
	velocity = direccion * velocidad
	move_and_slide()
	_animar(direccion)


func _animar(direccion: Vector2) -> void:
	if direccion == Vector2.ZERO:
		sprite.play("quieto_" + mirada)
		return
	if absf(direccion.x) >= absf(direccion.y):
		mirada = "lado"
		# El dibujo de lado mira a la derecha; para la izquierda se voltea.
		sprite.flip_h = direccion.x < 0.0
	else:
		mirada = "abajo" if direccion.y > 0.0 else "arriba"
		sprite.flip_h = false
	sprite.play("andar_" + mirada)
