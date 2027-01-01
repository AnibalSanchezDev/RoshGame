class_name ZonaDano
extends Area2D
## La parte de un cuerpo que puede recibir golpes.

@export var vida: Vida


func recibir(golpe: Golpe, origen: Vector2) -> bool:
	return vida.recibir(golpe, origen.direction_to(global_position))
