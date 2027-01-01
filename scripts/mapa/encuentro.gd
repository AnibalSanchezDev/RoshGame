class_name Encuentro
extends Resource
## Los enemigos de una calle. Si hay segunda tanda, sale al despertar a la primera.

@export var primera: Array[PackedScene] = []
@export var segunda: Array[PackedScene] = []
## 1 cerca de la salida, 3 cerca del jefe.
@export_range(1, 3) var dificultad := 1


func tandas() -> Array[Array]:
	var todas: Array[Array] = [primera]
	if not segunda.is_empty():
		todas.append(segunda)
	return todas
