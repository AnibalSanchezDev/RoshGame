class_name Dios
extends Resource
## Lo que da un dios al jurarle: su arma inicial, dos poderes y cómo pueden mejorar.

@export var nombre := ""
@export var color := Color.WHITE
@export var arma: Arma
@export var poderes: Array[Poder] = []
@export var mejoras: Array[Mejora] = []
