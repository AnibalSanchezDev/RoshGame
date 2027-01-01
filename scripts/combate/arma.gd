class_name Arma
extends Resource
## Un arma es una cadena de ataques. Cada dios dará la suya.

@export var nombre := ""
@export_multiline var descripcion := ""
@export var icono: Texture2D
@export var ataques: Array[Ataque] = []
## Tiempo para seguir la cadena antes de volver al primer ataque.
@export var margen_cadena := 0.35
