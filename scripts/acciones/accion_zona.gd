class_name AccionZona
extends Accion
## Deja en el suelo una zona que actúa durante un rato.

@export var escena: PackedScene
@export var golpe: Golpe
@export var duracion := 4.0
@export var distancia := 48.0
## Se mueve con quien la lanza.
@export var sigue := false


func ejecutar(quien: Node2D, origen: Vector2, direccion: Vector2, _al_acertar: Callable) -> void:
	var zona: Niebla = escena.instantiate()
	zona.position = origen + direccion * distancia
	zona.preparar(golpe, duracion)
	if sigue:
		zona.seguir = quien
	quien.add_sibling(zona)
