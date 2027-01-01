class_name Mejora
extends Resource
## Cambia cómo funciona un poder durante una partida. Cada dios tiene las suyas.

@export var nombre := ""
@export_multiline var descripcion := ""
## Hacia qué forma de jugar tira: trampas, distancia, invocaciones...
@export var estilo := ""
@export var icono: Texture2D
@export var poder: Poder
## Lo que hace el poder a partir de ahora.
@export var accion: Accion


func aplicada() -> Poder:
	var nuevo: Poder = poder.duplicate()
	nuevo.accion = accion
	nuevo.icono = icono
	nuevo.descripcion = descripcion
	return nuevo
