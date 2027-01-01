class_name TarjetaMejora
extends Panel
## Una mejora del menú: icono, nombre, estilo y qué cambia.

@export var normal: StyleBox
@export var resaltada: StyleBox

@onready var icono: TextureRect = $Icono
@onready var poder: Label = $Poder
@onready var nombre: Label = $Nombre
@onready var descripcion: Label = $Descripcion
@onready var estilo: Label = $Estilo

var marcada := false:
	set(valor):
		marcada = valor
		add_theme_stylebox_override("panel", resaltada if marcada else normal)


func pintar(mejora: Mejora) -> void:
	icono.texture = mejora.icono
	poder.text = mejora.poder.nombre
	nombre.text = mejora.nombre
	descripcion.text = mejora.descripcion
	estilo.text = mejora.estilo
