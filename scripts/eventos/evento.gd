class_name Evento
extends StaticBody2D
## Algo que te encuentras en una calle y que mejora uno de tus poderes.

@export var nombre := ""
@export var texto := ""
## Entre cuántas mejoras se elige.
@export var opciones := 2
## Vida que cuesta.
@export var coste_vida := 0
## Si tiene, hay que vencerlos antes de elegir.
@export var reto: Encuentro

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var marca: AnimatedSprite2D = $Marca
@onready var atencion: Atencion = $Atencion

var calle: Calle
var _reto_vencido := false


func _ready() -> void:
	atencion.texto = nombre
	atencion.usada.connect(_usar)
	if calle.casilla.evento_hecho:
		_apagar()


func _usar() -> void:
	if reto and not _reto_vencido:
		_activar(false)
		calle.limpiada.connect(_al_vencer, CONNECT_ONE_SHOT)
		calle.pelear(reto)
	else:
		calle.oferta_abierta.emit(self)


func terminar() -> void:
	calle.casilla.evento_hecho = true
	_apagar()


func _apagar() -> void:
	_activar(false)
	sprite.pause()
	sprite.self_modulate = Color(0.6, 0.6, 0.7)


func _al_vencer() -> void:
	_reto_vencido = true
	atencion.texto = "Elegir"
	_activar(true)


func _activar(si: bool) -> void:
	marca.visible = si
	atencion.activa = si
