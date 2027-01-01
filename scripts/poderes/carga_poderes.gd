class_name CargaPoderes
extends Node
## Lleva la energía y las recargas. Un poder necesita las dos cosas.

signal poderes_cambiados
signal usado(indice: int)
signal fallido(indice: int)

@export var energia_maxima := 100.0
@export var energia_inicial := 50.0

var poderes: Array[Poder] = []
var energia := 0.0
## Segundos que le faltan a cada poder.
var esperas: Array[float] = []


func _ready() -> void:
	energia = energia_inicial


func _physics_process(delta: float) -> void:
	for i in esperas.size():
		esperas[i] = maxf(esperas[i] - delta, 0.0)


func poner(nuevos: Array[Poder]) -> void:
	# Copia, para que las mejoras no toquen los de su dios.
	poderes = nuevos.duplicate()
	esperas.clear()
	for i in nuevos.size():
		esperas.append(0.0)
	poderes_cambiados.emit()


## Cambia un poder por su versión mejorada sin tocar su recarga.
func cambiar(indice: int, nuevo: Poder) -> void:
	poderes[indice] = nuevo
	poderes_cambiados.emit()


func ganar(cantidad: float) -> void:
	energia = clampf(energia + cantidad, 0.0, energia_maxima)


func tiene_energia(indice: int) -> bool:
	return energia >= poderes[indice].coste


func listo(indice: int) -> bool:
	return esperas[indice] <= 0.0 and tiene_energia(indice)


func gastar(indice: int) -> void:
	energia -= poderes[indice].coste
	esperas[indice] = poderes[indice].recarga
	usado.emit(indice)


func reiniciar() -> void:
	energia = energia_inicial
	esperas.fill(0.0)
