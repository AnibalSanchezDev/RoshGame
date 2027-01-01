class_name PanelMejoras
extends CanvasLayer
## Menú para elegir una mejora. Para el juego mientras está abierto.

signal _cerrado(elegida: Mejora)

@onready var titulo: Label = $Titulo
@onready var texto: Label = $Texto
@onready var tarjetas: Array[Node] = $Tarjetas.get_children()

var _mejoras: Array[Mejora] = []
var _marcada := 0
## Para no aceptar con la misma pulsación que lo abre.
var _espera := 0.0


func _ready() -> void:
	hide()
	for i in tarjetas.size():
		tarjetas[i].mouse_entered.connect(_marcar.bind(i))


## Devuelve la elegida, o null si se sale sin elegir.
func ofrecer(evento: Evento, mejoras: Array[Mejora]) -> Mejora:
	_mejoras = mejoras
	titulo.text = evento.nombre
	texto.text = evento.texto
	for i in tarjetas.size():
		tarjetas[i].visible = i < mejoras.size()
		if i < mejoras.size():
			tarjetas[i].pintar(mejoras[i])
	_marcar(0)
	_espera = 0.2
	get_tree().paused = true
	show()
	var elegida: Mejora = await _cerrado
	hide()
	get_tree().paused = false
	return elegida


func _process(delta: float) -> void:
	if not visible:
		return
	_espera -= delta
	if _espera > 0.0:
		return
	if Input.is_action_just_pressed("mover_derecha"):
		_marcar((_marcada + 1) % _mejoras.size())
	elif Input.is_action_just_pressed("mover_izquierda"):
		_marcar(posmod(_marcada - 1, _mejoras.size()))
	elif Input.is_action_just_pressed("atacar"):
		_cerrado.emit(_mejoras[_marcada])
	elif Input.is_action_just_pressed("esquivar"):
		_cerrado.emit(null)


func _marcar(indice: int) -> void:
	_marcada = indice
	for i in tarjetas.size():
		tarjetas[i].marcada = i == indice
