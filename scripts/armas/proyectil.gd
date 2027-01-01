class_name Proyectil
extends Area2D
## Objeto que vuela en línea recta y se rompe al chocar o al llegar a su alcance.
## Al romperse salpica: golpea a todo lo que haya cerca.

signal roto

@export var velocidad := 210.0
@export var alcance := 125.0
@export var vueltas_por_segundo := 3.0

var _direccion := Vector2.ZERO
var _golpe: Golpe
var _recorrido := 0.0
var _rota := false

@onready var sprite: Sprite2D = $Sprite
@onready var salpicadura: AnimatedSprite2D = $Salpicadura
@onready var zona_golpe: ZonaGolpe = $ZonaGolpe


func _ready() -> void:
	area_entered.connect(func(_area: Area2D) -> void: romper())
	body_entered.connect(func(_cuerpo: Node2D) -> void: romper())


func lanzar(direccion: Vector2, golpe: Golpe) -> void:
	_direccion = direccion
	_golpe = golpe


func _physics_process(delta: float) -> void:
	if _rota:
		return
	position += _direccion * velocidad * delta
	_recorrido += velocidad * delta
	sprite.frame = int(_recorrido / velocidad * vueltas_por_segundo * 4.0) % 4
	# Vuela con un poco de arco.
	sprite.position.y = -10.0 - sin(minf(_recorrido / alcance, 1.0) * PI) * 5.0
	if _recorrido >= alcance:
		romper()


func romper() -> void:
	if _rota:
		return
	_rota = true
	sprite.hide()
	salpicadura.show()
	salpicadura.play()
	zona_golpe.activar(_golpe)
	roto.emit()
	for i in 4:
		await get_tree().physics_frame
	zona_golpe.desactivar()
	if salpicadura.is_playing():
		await salpicadura.animation_finished
	queue_free()
