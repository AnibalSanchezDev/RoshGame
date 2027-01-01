class_name Golpe
extends Resource
## Lo que recibe quien es golpeado. Lo usan las armas, los poderes y los enemigos.

## Con 0 no quita vida, pero sí aplica sus etiquetas.
@export var dano := 1
## Velocidad con la que se aparta a quien lo recibe, en píxeles por segundo.
@export var empuje := 0.0
## Etiquetas como "empujar" o "marear", para que unos efectos reaccionen a otros.
@export var etiquetas: Array[StringName] = []


func potenciado(veces: float) -> Golpe:
	var copia: Golpe = duplicate()
	copia.dano = roundi(dano * veces)
	copia.empuje = empuje * veces
	return copia
