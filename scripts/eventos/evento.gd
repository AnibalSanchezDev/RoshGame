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
@onready var cartel: Label = $Cartel
@onready var cerca: Area2D = $Cerca

var calle: Calle
var _reto_vencido := false


func _ready() -> void:
	cartel.hide()
	cerca.body_entered.connect(_al_acercarse)
	cerca.body_exited.connect(_al_alejarse)
	if calle.casilla.evento_hecho:
		_apagar()


func _usar() -> void:
	if reto and not _reto_vencido:
		_dejar_de_atender()
		marca.hide()
		calle.limpiada.connect(_al_vencer, CONNECT_ONE_SHOT)
		calle.pelear(reto)
	else:
		calle.oferta_abierta.emit(self)


func terminar() -> void:
	calle.casilla.evento_hecho = true
	_dejar_de_atender()
	_apagar()


func _apagar() -> void:
	marca.hide()
	sprite.pause()
	sprite.self_modulate = Color(0.6, 0.6, 0.7)


func _al_vencer() -> void:
	_reto_vencido = true
	marca.show()
	for cuerpo in cerca.get_overlapping_bodies():
		_al_acercarse(cuerpo)


func _al_acercarse(cuerpo: Node2D) -> void:
	if cuerpo is Jugador and marca.visible:
		cuerpo.interactuar = _usar
		cartel.text = "J %s" % ("Elegir" if _reto_vencido else nombre)
		cartel.show()


func _al_alejarse(cuerpo: Node2D) -> void:
	if cuerpo is Jugador:
		_dejar_de_atender()


func _dejar_de_atender() -> void:
	cartel.hide()
	if calle.jugador.interactuar == _usar:
		calle.jugador.interactuar = Callable()
