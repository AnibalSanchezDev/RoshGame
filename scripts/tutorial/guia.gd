class_name Guia
extends CanvasLayer
## El cartel del tutorial: qué hacer ahora, cuánto falta y una señal en el sitio.

signal saltada

## Cuánto hay que mantener el botón para saltarse el tutorial.
const MANTENER := 0.8
## La señal no se sale de aquí aunque el sitio quede fuera de la pantalla.
const VISIBLE := Rect2(14, 14, 292, 108)
const ALTO_SENAL := 12.0

@onready var texto: Label = $Cartel/Texto
@onready var cuenta: Label = $Cartel/Cuenta
@onready var saltar: Label = $Cartel/Saltar
@onready var tiempo: ColorRect = $Cartel/Tiempo
@onready var senal: AnimatedSprite2D = $Senal

## Devuelve el punto de la sala que hay que señalar. Vacío si no hay ninguno.
var _donde := Callable()
var _frase := ""
var _mando := false
var _pulsado := 0.0


func _ready() -> void:
	hide()
	# Después de que se mueva la cámara.
	process_priority = 100


func ensenar(frase: String, donde := Callable()) -> void:
	_frase = frase
	_donde = donde
	cuenta.text = ""
	texto.modulate = Color.WHITE
	_escribir()
	senal.hide()
	show()


func contar(llevas: int, hacen_falta: int) -> void:
	cuenta.text = "%d de %d" % [llevas, hacen_falta] if hacen_falta > 1 else ""


func felicitar(frase := "¡Bien!") -> void:
	ensenar(frase)
	texto.modulate = Color("6fd6cf")


func _input(evento: InputEvent) -> void:
	var antes := _mando
	if evento is InputEventJoypadButton or evento is InputEventJoypadMotion:
		_mando = true
	elif evento is InputEventKey or evento is InputEventMouse:
		_mando = false
	if _mando != antes:
		_escribir()


func _process(delta: float) -> void:
	if not visible:
		return
	_pulsado = _pulsado + delta if Input.is_action_pressed("saltar") else 0.0
	tiempo.size.x = roundf(saltar.size.x * minf(_pulsado / MANTENER, 1.0))
	if _pulsado >= MANTENER:
		hide()
		saltada.emit()
		return
	senal.visible = _donde.is_valid()
	if senal.visible:
		var punto: Vector2 = get_viewport().get_canvas_transform() * (_donde.call() as Vector2)
		punto.y -= ALTO_SENAL
		senal.position = punto.clamp(VISIBLE.position, VISIBLE.end).round()


func _escribir() -> void:
	texto.text = Botones.poner(_frase, _mando)
	saltar.text = Botones.poner("Mantén {saltar} para saltarlo", _mando)
