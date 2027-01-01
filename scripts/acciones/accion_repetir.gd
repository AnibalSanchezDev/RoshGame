class_name AccionRepetir
extends Accion
## Repite lo último que lanzó el jugador, desde el mismo sitio y un rato después.

@export var escena: PackedScene
@export var espera := 1.0

@export_group("Mejoras")
## Cuántas veces más fuerte es el golpe repetido.
@export var potencia := 1.0
## Se queda plantado hasta que alguien se acerca, en vez de repetirse solo.
@export var trampa := false
@export var trampa_duracion := 15.0


func disponible(quien: Node2D) -> bool:
	return quien is Jugador and (quien as Jugador).ultimo != null


func ejecutar(quien: Node2D, _origen: Vector2, _direccion: Vector2, al_acertar: Callable) -> void:
	var eco: Eco = escena.instantiate()
	var que := (quien as Jugador).ultimo
	eco.preparar(que if potencia == 1.0 else que.potenciada(potencia), espera, al_acertar)
	if trampa:
		eco.plantar(trampa_duracion)
	quien.add_sibling(eco)
