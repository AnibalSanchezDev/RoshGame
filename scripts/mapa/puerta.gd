class_name Puerta
extends StaticBody2D
## Salida de una calle. Se pone justo en la línea donde termina el suelo.
## Si no lleva a ningún sitio se tapia, y mientras queden enemigos la cierra el campo.

signal cruzada(puerta: Puerta)

enum Lado { NORTE, ESTE, SUR, OESTE }
enum Estado { TAPIADA, CERRADA, ABIERTA }

const DIRECCIONES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
## A qué distancia de la puerta aparece quien entra por ella.
const PASO := 24.0

@export var lado := Lado.NORTE

@onready var tapa: Sprite2D = $Tapa
@onready var barrera: AnimatedSprite2D = $Barrera
@onready var colision: CollisionShape2D = $Colision
@onready var salida: Area2D = $Salida

var estado := Estado.TAPIADA


func _ready() -> void:
	salida.body_entered.connect(_al_entrar)


func direccion() -> Vector2i:
	return DIRECCIONES[lado]


## Dónde aparece quien llega por esta puerta. Los pies del jugador quedan dentro.
func entrada() -> Vector2:
	return position - Vector2(direccion()) * PASO


func poner(nuevo: Estado) -> void:
	estado = nuevo
	tapa.visible = estado == Estado.TAPIADA
	barrera.visible = estado == Estado.CERRADA
	colision.set_deferred("disabled", estado == Estado.ABIERTA)
	# Al abrirse también cuenta quien ya estaba pegado a la salida.
	salida.set_deferred("monitoring", estado == Estado.ABIERTA)


func _al_entrar(cuerpo: Node2D) -> void:
	if estado == Estado.ABIERTA and cuerpo is Jugador:
		cruzada.emit(self)
