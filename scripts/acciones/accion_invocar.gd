class_name AccionInvocar
extends Accion
## Llama a vecinos que pelean contigo un rato.

@export var escena: PackedScene
@export var golpe: Golpe
@export var cantidad := 1
@export var duracion := 4.0
## Cuántos puede tener a la vez quien los llama. 0 es sin límite.
@export var maximo := 0
@export var distancia := 16.0


func ejecutar(quien: Node2D, origen: Vector2, direccion: Vector2, al_acertar: Callable) -> void:
	_hacer_sitio(quien)
	for i in cantidad:
		# Si son varios, se reparten alrededor.
		var hacia := direccion.rotated(TAU * i / cantidad)
		var vecino: Vecino = escena.instantiate()
		vecino.position = _punto_libre(quien, origen, origen + hacia * distancia)
		vecino.preparar(quien, golpe, duracion, al_acertar)
		quien.add_sibling(vecino)


func _hacer_sitio(quien: Node2D) -> void:
	if maximo <= 0:
		return
	var suyos: Array[Vecino] = []
	for nodo in quien.get_tree().get_nodes_in_group("vecinos_aliados"):
		var vecino := nodo as Vecino
		if vecino.quien == quien and vecino.golpe == golpe and not vecino.se_va:
			suyos.append(vecino)
	while suyos.size() + cantidad > maximo and not suyos.is_empty():
		suyos.pop_front().irse()


## No los hace aparecer al otro lado de una pared ni dentro de un mueble.
func _punto_libre(quien: Node2D, origen: Vector2, punto: Vector2) -> Vector2:
	var hasta := punto + origen.direction_to(punto) * 6.0
	var rayo := PhysicsRayQueryParameters2D.create(origen, hasta, 1)
	return origen if quien.get_world_2d().direct_space_state.intersect_ray(rayo) else punto
