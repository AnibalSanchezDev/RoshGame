class_name Vida
extends Node
## Puntos de vida de cualquier cosa que se pueda golpear.

signal cambiada(actual: int, maxima: int)
signal golpeada(golpe: Golpe, direccion: Vector2)
signal agotada

@export var maxima := 5
## Recibe golpes, pero nunca pierde vida.
@export var inagotable := false

var invulnerable := false
@onready var actual := maxima


## Devuelve false si el golpe no ha tenido efecto.
func recibir(golpe: Golpe, direccion: Vector2) -> bool:
	if invulnerable or actual <= 0:
		return false
	if not inagotable:
		actual = maxi(actual - golpe.dano, 0)
		cambiada.emit(actual, maxima)
	golpeada.emit(golpe, direccion)
	if actual == 0:
		agotada.emit()
	return true


func llenar() -> void:
	actual = maxima
	cambiada.emit(actual, maxima)


func curar(cuanto: int) -> void:
	if actual > 0:
		actual = mini(actual + cuanto, maxima)
		cambiada.emit(actual, maxima)
