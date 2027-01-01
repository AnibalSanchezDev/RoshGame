class_name Zona
extends Resource
## Con qué se monta el mapa de una zona. Para añadir una calle basta con sumarla aquí.

@export var nombre := ""
## Por dónde se empieza. No tiene enemigos.
@export var inicio: PackedScene
## Calles normales. Se reparten al azar, sin repetir mientras queden otras.
@export var calles: Array[PackedScene] = []
## La calle del jefe, siempre la más lejana.
@export var final: PackedScene
## Cuántas calles hay en total, contando la primera y la del jefe.
@export var cuantas := 8
## Qué enemigos salen, de más fácil a más difícil.
@export var encuentros: Array[Encuentro] = []
@export var eventos: Array[PackedScene] = []
## En cuántas calles hay un evento en vez de enemigos.
@export var cuantos_eventos := 2
