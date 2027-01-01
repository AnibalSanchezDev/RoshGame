class_name Tarjeta
extends Panel
## Una tarjeta del menú de opciones.

@export var normal: StyleBox
@export var resaltada: StyleBox

@onready var icono: TextureRect = $Icono
@onready var encima: Label = $Encima
@onready var nombre: Label = $Nombre
@onready var texto: Label = $Texto
@onready var debajo: Label = $Debajo

var marcada := false:
	set(valor):
		marcada = valor
		add_theme_stylebox_override("panel", resaltada if marcada else normal)


func pintar(opcion: Dictionary) -> void:
	icono.texture = opcion.icono
	encima.text = opcion.encima
	nombre.text = opcion.nombre
	texto.text = opcion.texto
	debajo.text = opcion.debajo
