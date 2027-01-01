class_name Botones
extends RefCounted
## Cómo se llama cada botón, según se juegue con teclado o con mando.

const TECLADO := {
	"mover": "WASD", "atacar": "J", "esquivar": "Espacio",
	"poder_1": "Q", "poder_2": "E", "saltar": "Esc",
}
const MANDO := {
	"mover": "el stick", "atacar": "X", "esquivar": "A",
	"poder_1": "Y", "poder_2": "B", "saltar": "Start",
}


## Cambia {atacar}, {esquivar} y los demás por su botón.
static func poner(texto: String, mando: bool) -> String:
	return texto.format(MANDO if mando else TECLADO)
