class_name Atencion
extends Area2D
## Zona en la que el botón de atacar sirve para tratar con lo que hay delante.

signal usada
signal acercado
signal alejado

@export var texto := "":
	set(valor):
		texto = valor
		if cartel:
			cartel.text = "J " + texto
@export var radio := 38.0

@onready var cartel: Label = $Cartel

var activa := true:
	set(valor):
		activa = valor
		if _jugador:
			_poner(valor)

var _jugador: Jugador


func _ready() -> void:
	var circulo := CircleShape2D.new()
	circulo.radius = radio
	$Forma.shape = circulo
	cartel.text = "J " + texto
	cartel.hide()
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)


func _al_entrar(cuerpo: Node2D) -> void:
	if cuerpo is Jugador:
		_jugador = cuerpo
		_poner(activa)
		if activa:
			acercado.emit()


func _al_salir(cuerpo: Node2D) -> void:
	if cuerpo == _jugador:
		_poner(false)
		_jugador = null
		alejado.emit()


func _poner(si: bool) -> void:
	cartel.visible = si
	if si:
		_jugador.interactuar = usada.emit
	elif _jugador.interactuar == usada.emit:
		_jugador.interactuar = Callable()
