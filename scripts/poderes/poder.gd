class_name Poder
extends Resource
## Un poder. Para crear otro con efectos que ya existen basta con un archivo nuevo.

@export var nombre := ""
@export_multiline var descripcion := ""
@export var icono: Texture2D
## Segundos hasta poder usarlo otra vez.
@export var recarga := 8.0
## Energía que gasta. Se gana golpeando.
@export var coste := 30.0
@export var accion: Accion
