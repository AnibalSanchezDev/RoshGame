class_name Mareo
extends Node2D
## Estado de quien recibe un golpe con la etiqueta "marear". Enseña unas estrellas
## y avisa a su dueño, que decide qué hace al estar mareado.

const ETIQUETA := &"marear"

@export var vida: Vida
@export var duracion := 2.5

var activo := false
var _queda := 0.0


func _ready() -> void:
	hide()
	vida.golpeada.connect(_al_recibir_golpe)
	vida.agotada.connect(quitar)


func _physics_process(delta: float) -> void:
	if activo:
		_queda -= delta
		if _queda <= 0.0:
			quitar()


func quitar() -> void:
	activo = false
	hide()


func _al_recibir_golpe(golpe: Golpe, _direccion: Vector2) -> void:
	if ETIQUETA in golpe.etiquetas:
		activo = true
		_queda = duracion
		show()
