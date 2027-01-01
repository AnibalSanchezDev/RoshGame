class_name Tamborilera
extends Enemigo
## No ataca. Mientras toca, los enemigos dentro de su anillo van más rápido.
## Si la golpeas, pierde el ritmo un rato.

const GRUPO := &"tamborileras"

@export var multiplica := 1.5
## Medio ancho y medio alto del anillo.
@export var anillo_radio := Vector2(62, 30)
@export var pierde_ritmo := 1.8

@onready var anillo: AnimatedSprite2D = $Anillo

var _callada := 0.0


func _ready() -> void:
	super()
	add_to_group(GRUPO)


## El ritmo que le toca a un enemigo según las tamborileras que tenga cerca.
static func ritmo_en(enemigo: Enemigo) -> float:
	var mejor := 1.0
	for nodo in enemigo.get_tree().get_nodes_in_group(GRUPO):
		var tamborilera := nodo as Tamborilera
		if tamborilera != enemigo and tamborilera.alcanza(enemigo.global_position):
			mejor = maxf(mejor, tamborilera.multiplica)
	return mejor


func toca() -> bool:
	return not despierto and _aparece <= 0.0 and _callada <= 0.0 and not esta_mareado()


func alcanza(punto: Vector2) -> bool:
	return toca() and ((punto - global_position) / anillo_radio).length() <= 1.0


func _pensar(delta: float) -> void:
	_callada = maxf(_callada - delta, 0.0)
	if toca() != anillo.visible:
		anillo.visible = toca()
		# El anillo late con los golpes del tambor si empiezan a la vez.
		anillo.play()
		anillo.set_frame_and_progress(0, 0.0)
		sprite.set_frame_and_progress(0, 0.0)
	if not toca():
		animar("sin_ritmo")
		return
	# Sigue a los suyos para que no salgan del anillo.
	var amigo := _amigo_cercano()
	if amigo and global_position.distance_to(amigo.global_position) > 30.0:
		andar_hacia(global_position.direction_to(amigo.global_position), 1.0, &"tocar")
	else:
		animar("tocar")


func _amigo_cercano() -> Enemigo:
	var mejor: Enemigo = null
	var distancia := INF
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		var otro := nodo as Enemigo
		if otro is Tamborilera or otro.despierto:
			continue
		var d := global_position.distance_to(otro.global_position)
		if d < distancia:
			distancia = d
			mejor = otro
	return mejor


func _al_recibir_golpe(recibido: Golpe, direccion: Vector2) -> void:
	super(recibido, direccion)
	if recibido.dano > 0:
		_callada = pierde_ritmo
		_dolido = 0.33
		hacer("golpeado")


func despertar() -> void:
	anillo.hide()
	super()
