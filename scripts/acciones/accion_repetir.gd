class_name AccionRepetir
extends Accion
## Repite lo último que lanzó el jugador, desde el mismo sitio y un rato después.

@export var escena: PackedScene
@export var espera := 1.0


func disponible(quien: Node2D) -> bool:
	return quien is Jugador and (quien as Jugador).ultimo != null


func ejecutar(quien: Node2D, _origen: Vector2, _direccion: Vector2, al_acertar: Callable) -> void:
	var eco: Eco = escena.instantiate()
	eco.preparar((quien as Jugador).ultimo, espera, al_acertar)
	quien.add_sibling(eco)
