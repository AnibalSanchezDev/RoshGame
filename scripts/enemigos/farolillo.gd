class_name Farolillo
extends Node2D
## Vuela en arco hasta un punto marcado en el suelo y deja fuego unos segundos.

@export var vuelo := 0.8
@export var altura := 42.0
@export var fuego_duracion := 2.6
@export var estela: SpriteFrames

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var marca: Sprite2D = $Marca
@onready var estallido: AnimatedSprite2D = $Estallido
@onready var fuego: AnimatedSprite2D = $Fuego
@onready var zona_golpe: ZonaGolpe = $ZonaGolpe

const ALTURA_SALIDA := 6.0
const ENTRE_ESTELAS := 0.034
## Cada cuánto vuelve a quemar a quien sigue dentro.
const PULSO := 0.5

var _desde: Vector2
var _hasta: Vector2
var _golpe: Golpe
var _capas := 0
var _lanzador: ZonaDano
var _tiempo := 0.0
var _pulso := 0.0
var _ardiendo := false
var _apagandose := false
var _falta_estela := 0.0


func preparar(desde: Vector2, hasta: Vector2, golpe: Golpe, capas: int, lanzador: ZonaDano) -> void:
	_desde = desde
	_hasta = hasta
	_golpe = golpe
	_capas = capas
	_lanzador = lanzador
	# El nodo está ya en el sitio de caída; lo que vuela es el dibujo.
	position = hasta


func _ready() -> void:
	zona_golpe.capas = _capas
	zona_golpe.ignorar = _lanzador
	estallido.hide()
	fuego.hide()


func _physics_process(delta: float) -> void:
	_tiempo += delta
	if not _ardiendo:
		var parte := minf(_tiempo / vuelo, 1.0)
		var suelo := _desde.lerp(_hasta, parte) - _hasta
		var alto := lerpf(ALTURA_SALIDA, 4.0, parte) + sin(parte * PI) * altura
		sprite.position = suelo - Vector2(0, alto)
		marca.modulate.a = 0.35 + 0.65 * parte
		_falta_estela -= delta
		if _falta_estela <= 0.0:
			_falta_estela = ENTRE_ESTELAS
			_soltar_estela()
		if parte >= 1.0:
			_prender()
		return
	_pulso -= delta
	if _tiempo >= fuego_duracion:
		if not _apagandose:
			_apagandose = true
			zona_golpe.desactivar()
			fuego.play("apagado")
			fuego.animation_finished.connect(queue_free)
	elif _pulso <= 0.0:
		_pulso = PULSO
		zona_golpe.activar(_golpe)


func _prender() -> void:
	_ardiendo = true
	_tiempo = 0.0
	sprite.hide()
	marca.hide()
	estallido.show()
	estallido.play()
	await estallido.animation_finished
	estallido.hide()
	fuego.show()
	fuego.play("fuego")


func _soltar_estela() -> void:
	var chispa := AnimatedSprite2D.new()
	chispa.sprite_frames = estela
	chispa.position = sprite.position
	chispa.show_behind_parent = true
	add_child(chispa)
	chispa.play("estela")
	chispa.animation_finished.connect(chispa.queue_free)
