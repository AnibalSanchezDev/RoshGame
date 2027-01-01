class_name PanelOpciones
extends CanvasLayer
## Menú de tarjetas para elegir mejoras, comprar o jurar. Para el juego al abrirse.

signal _cerrado(elegida: int)

@onready var titulo: Label = $Titulo
@onready var texto: Label = $Texto
@onready var ayuda: Label = $Ayuda
@onready var tarjetas: Array[Node] = $Tarjetas.get_children()

var _cuantas := 0
var _marcada := 0
## Todas las tarjetas van juntas: se acepta o no, sin elegir una.
var _juntas := false
## Para no aceptar con la misma pulsación que lo abre.
var _espera := 0.0


func _ready() -> void:
	hide()
	for i in tarjetas.size():
		tarjetas[i].mouse_entered.connect(_marcar.bind(i))


## Cada opción lleva icono, encima, nombre, texto y debajo.
## Devuelve el número de la elegida, o -1 si se sale sin elegir.
func ofrecer(el_titulo: String, el_texto: String, opciones: Array[Dictionary],
		la_ayuda := "J Elegir    Espacio Salir", juntas := false, marcada := 0) -> int:
	titulo.text = el_titulo
	texto.text = el_texto
	ayuda.text = la_ayuda
	_cuantas = opciones.size()
	_juntas = juntas
	for i in tarjetas.size():
		tarjetas[i].visible = i < _cuantas
		if i < _cuantas:
			tarjetas[i].pintar(opciones[i])
	_marcar(marcada)
	_espera = 0.2
	get_tree().paused = true
	show()
	var elegida: int = await _cerrado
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
		_marcar((_marcada + 1) % _cuantas)
	elif Input.is_action_just_pressed("mover_izquierda"):
		_marcar(posmod(_marcada - 1, _cuantas))
	elif Input.is_action_just_pressed("atacar"):
		_cerrado.emit(_marcada)
	elif Input.is_action_just_pressed("esquivar"):
		_cerrado.emit(-1)


func _marcar(indice: int) -> void:
	_marcada = indice
	for i in tarjetas.size():
		tarjetas[i].marcada = _juntas or i == indice
