class_name BarraJefe
extends ColorRect
## Vida del jefe, arriba en el centro.

@export var ancho := 138.0

@onready var lleno: ColorRect = $Lleno


func _ready() -> void:
	hide()


func seguir(vida: Vida) -> void:
	vida.cambiada.connect(_pintar)
	_pintar(vida.actual, vida.maxima)
	show()


func _pintar(actual: int, maxima: int) -> void:
	lleno.size.x = roundf(ancho * actual / maxima)
