class_name AccionProyectil
extends Accion
## Lanza un objeto en línea recta.

@export var escena: PackedScene
@export var golpe: Golpe
## Lo que pasa donde se rompe, además del golpe.
@export var al_romper: Accion


func ejecutar(quien: Node2D, origen: Vector2, direccion: Vector2, al_acertar: Callable) -> void:
	var proyectil: Proyectil = escena.instantiate()
	proyectil.position = origen + direccion * 6.0
	proyectil.lanzar(direccion, golpe)
	quien.add_sibling(proyectil)
	if al_romper:
		proyectil.roto.connect(func() -> void:
			al_romper.ejecutar.call_deferred(proyectil, proyectil.position, direccion, al_acertar))
	proyectil.zona_golpe.acertado.connect(func(_zona: ZonaDano) -> void:
		if al_acertar.is_valid():
			al_acertar.call(golpe, true))
