class_name Parroquiano
extends StaticBody2D
## Alguien de la taberna con quien se habla: un dios sentado o la tabernera.
## Al acercarse habla, y de vez en cuando hace un gesto.

## Vacío si no es un dios.
@export var dios: Dios
@export var frase := ""
## Gestos sueltos que hace cuando nadie le habla.
@export var gestos: Array[StringName] = []
@export var entre_gestos := 6.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var atencion: Atencion = $Atencion
@onready var aro: Sprite2D = get_node_or_null("Aro")

var jurado := false:
	set(valor):
		jurado = valor
		if aro:
			aro.visible = valor

var _falta := 0.0


func _ready() -> void:
	jurado = false
	_falta = entre_gestos * randf_range(0.5, 1.5)
	sprite.play("quieto")
	sprite.animation_finished.connect(_al_acabar_gesto)
	atencion.acercado.connect(sprite.play.bind(&"hablar"))
	atencion.alejado.connect(sprite.play.bind(&"quieto"))


func _process(delta: float) -> void:
	_falta -= delta
	if _falta <= 0.0 and sprite.animation == &"quieto" and not gestos.is_empty():
		_falta = entre_gestos * randf_range(0.7, 1.3)
		sprite.play(gestos.pick_random())


func hacer(gesto: StringName) -> void:
	sprite.play(gesto)


func _al_acabar_gesto() -> void:
	sprite.play("quieto")
