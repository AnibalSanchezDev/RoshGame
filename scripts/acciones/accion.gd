class_name Accion
extends Resource
## Lo que ocurre al usar un arma o un poder. Cada tipo de efecto es un script que
## hereda de este, así que los poderes y las armas se montan con las mismas piezas.


## quien: nodo que la lanza. Lo que aparezca se añade junto a él.
## al_acertar: se llama con (golpe, se_nota) cada vez que se da a alguien.
func ejecutar(_quien: Node2D, _origen: Vector2, _direccion: Vector2, _al_acertar: Callable) -> void:
	pass


## Algunas acciones no siempre se pueden usar.
func disponible(_quien: Node2D) -> bool:
	return true
