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
## Si devuelve true, alguien ha parado el golpe y no llega a doler.
var parar_golpe := Callable()
@onready var actual := maxima
var _ampliada := 0


## Devuelve false si el golpe no ha tenido efecto.
func recibir(golpe: Golpe, direccion: Vector2) -> bool:
	if invulnerable or actual <= 0:
		return false
	if golpe.dano > 0 and parar_golpe.is_valid() and parar_golpe.call():
		return true
	if not inagotable:
		actual = maxi(actual - golpe.dano, 0)
		cambiada.emit(actual, maxima)
	golpeada.emit(golpe, direccion)
	if actual == 0:
		agotada.emit()
	return true


## Suma vida máxima a la normal y la llena.
func ampliar(cuanto: int) -> void:
	maxima += cuanto - _ampliada
	_ampliada = cuanto
	llenar()


func llenar() -> void:
	actual = maxima
	cambiada.emit(actual, maxima)


## Quita vida sin que cuente como un golpe.
func pagar(cuanto: int) -> void:
	actual = maxi(actual - cuanto, 1)
	cambiada.emit(actual, maxima)


func curar(cuanto: int) -> void:
	if actual > 0:
		actual = mini(actual + cuanto, maxima)
		cambiada.emit(actual, maxima)
