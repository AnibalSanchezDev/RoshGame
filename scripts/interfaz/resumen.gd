class_name Resumen
extends CanvasLayer
## Cómo ha ido la partida, al ganar o al caer.

signal cerrado

@onready var titulo: Label = $Titulo
@onready var ganadas: Label = $Ganadas
@onready var quedan: Label = $Quedan

var _espera := 0.0


func _ready() -> void:
	hide()


func ensenar(victoria: bool, las_ganadas: int, las_que_quedan: int) -> void:
	titulo.text = "La plaza vuelve a tener nombre" if victoria else "Te has quedado sin fuerzas"
	ganadas.text = "Monedas ganadas: %d" % las_ganadas
	quedan.text = "Te quedas con %d" % las_que_quedan
	_espera = 0.5
	get_tree().paused = true
	show()
	await cerrado
	get_tree().paused = false


func _process(delta: float) -> void:
	if visible:
		_espera -= delta
		if _espera <= 0.0 and Input.is_action_just_pressed("atacar"):
			cerrado.emit()
