extends StaticBody2D
## Muñeco de paja para probar golpes. Se rompe y vuelve a aparecer.

@export var tarda_en_volver := 1.6

@onready var vida: Vida = $Vida
@onready var sprite: Sprite2D = $Sprite
@onready var briznas: CPUParticles2D = $Briznas
@onready var mareo: Mareo = $Mareo
@onready var forma: CollisionShape2D = $Colision

var _animacion: Tween


func _ready() -> void:
	vida.golpeada.connect(_al_recibir_golpe)
	vida.agotada.connect(_al_agotarse)


func _process(_delta: float) -> void:
	# Mareado, se tambalea.
	sprite.position.x = roundf(sin(Time.get_ticks_msec() * 0.008) * 2.0) if mareo.activo else 0.0


func _al_recibir_golpe(golpe: Golpe, direccion: Vector2) -> void:
	if golpe.dano == 0:
		return
	briznas.direction = direccion
	briznas.restart()
	sprite.flip_h = direccion.x < 0.0
	if _animacion:
		_animacion.kill()
	_animacion = create_tween()
	_destello(1.0)
	sprite.frame = 1
	_animacion.tween_interval(0.07)
	_animacion.tween_callback(_destello.bind(0.0))
	_animacion.tween_interval(0.05)
	_animacion.tween_property(sprite, "frame", 2, 0.0)
	_animacion.tween_interval(0.09)
	_animacion.tween_property(sprite, "frame", 0, 0.0)


func _destello(cantidad: float) -> void:
	(sprite.material as ShaderMaterial).set_shader_parameter("cantidad", cantidad)


func _al_agotarse() -> void:
	sprite.hide()
	forma.set_deferred("disabled", true)
	await get_tree().create_timer(tarda_en_volver).timeout
	# No reaparece encima del jugador.
	while _jugador_cerca():
		await get_tree().create_timer(0.2).timeout
	forma.disabled = false
	sprite.show()
	vida.llenar()


func _jugador_cerca() -> bool:
	var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
	return jugador != null and jugador.global_position.distance_to(global_position) < 18.0
