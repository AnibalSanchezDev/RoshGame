class_name CampoRojo
extends StaticBody2D
## El campo magnético que roba los nombres. Quema al tocarlo, y puede atraer o
## empujar al jugador.

const COLOR := Color("fa1846")
const APLASTADO := 0.7
const ALCANCE := 220.0

@export var fuerza := 62.0
@export var golpe: Golpe

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var brillo: AnimatedSprite2D = $Brillo
@onready var zona_golpe: ZonaGolpe = $ZonaGolpe

var activo := true
## 1 atrae, -1 empuja, 0 nada.
var sentido := 0
var _queda := 0.0


func _ready() -> void:
	zona_golpe.capas = ZonaGolpe.CAPA_JUGADOR
	zona_golpe.acertado.connect(func(_zona: ZonaDano) -> void: zona_golpe.activar.call_deferred(golpe))
	zona_golpe.activar(golpe)


func encender() -> void:
	activo = true
	sentido = 0
	zona_golpe.activar(golpe)
	sprite.play()
	sprite.self_modulate = Color.WHITE
	brillo.modulate.a = 1.0


func tirar(atrae: bool, duracion: float) -> void:
	if activo:
		sentido = 1 if atrae else -1
		_queda = duracion


func apagar() -> void:
	activo = false
	sentido = 0
	zona_golpe.desactivar()
	sprite.pause()
	var fundido := create_tween()
	fundido.tween_property(brillo, "modulate:a", 0.0, 0.8)
	fundido.parallel().tween_property(sprite, "self_modulate", Color(0.5, 0.5, 0.6), 0.8)
	_empujar(Vector2.ZERO)


func _physics_process(delta: float) -> void:
	if sentido != 0:
		_queda -= delta
		if _queda <= 0.0:
			sentido = 0
	queue_redraw()
	if sentido == 0:
		_empujar(Vector2.ZERO)
		return
	var jugador := get_tree().get_first_node_in_group("jugador") as Jugador
	if jugador:
		_empujar(jugador.global_position.direction_to(global_position) * fuerza * sentido)


func _empujar(corriente: Vector2) -> void:
	var jugador := get_tree().get_first_node_in_group("jugador") as Jugador
	if jugador:
		jugador.corriente = corriente


func _draw() -> void:
	if sentido == 0:
		return
	# Anillos que se cierran si atrae y se abren si empuja.
	for anillo in 4:
		var parte := fposmod(anillo / 4.0 - sentido * _queda * 0.9, 1.0)
		var radio := 24.0 + parte * ALCANCE
		var alfa := sin(parte * PI) * 0.55 * clampf(_queda * 4.0, 0.0, 1.0)
		var puntos := int(radio * 1.1)
		for i in puntos:
			if i % 6 < 3:
				var angulo := TAU * i / puntos
				draw_rect(Rect2(Vector2(cos(angulo) * radio, sin(angulo) * radio * APLASTADO).round(), Vector2(2, 1)), Color(COLOR, alfa))
