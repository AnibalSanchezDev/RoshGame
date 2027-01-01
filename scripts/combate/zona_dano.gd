class_name ZonaDano
extends Area2D
## La parte de un cuerpo que puede recibir golpes.

@export var vida: Vida


func recibir(golpe: Golpe, origen: Vector2) -> bool:
	return vida.recibir(golpe, origen.direction_to(global_position))


## El objetivo vivo más cercano a un punto, o null si no hay ninguno a esa distancia.
static func mas_cercana(arbol: SceneTree, punto: Vector2, distancia: float, excepto: ZonaDano = null) -> ZonaDano:
	var mejor: ZonaDano = null
	for nodo in arbol.get_nodes_in_group("objetivos"):
		var zona := nodo as ZonaDano
		if zona == excepto or zona.vida.actual <= 0:
			continue
		var d := punto.distance_to(zona.global_position)
		if d < distancia:
			distancia = d
			mejor = zona
	return mejor
