class_name Vecino
extends CharacterBody2D
## Vecino de fiesta que pelea a tu lado. El anillo turquesa indica que es de los tuyos.

@export var aspectos: Array[SpriteFrames] = []
@export var velocidad := 100.0
@export var vista := 170.0
@export var alcance := 18.0
@export var entre_golpes := 0.9

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var anillo: Sprite2D = $Anillo
@onready var confeti: AnimatedSprite2D = $Confeti

var quien: Node2D
var golpe: Golpe
var se_va := false
## La acción que lo ha llamado.
var accion: Accion
var golpe_al_irse: Golpe
var estallido: PackedScene
## Da vueltas alrededor del jugador y le para los golpes.
var guardia := false

var _al_acertar: Callable
var _vuelta := 0.0
var _queda := 4.0
var _objetivo: ZonaDano
var _espera_busqueda := 0.0
var _espera_golpe := 0.25
var _hacia := "abajo"
static var _turno := 0


func preparar(nuevo_quien: Node2D, nuevo_golpe: Golpe, duracion: float, al_acertar: Callable) -> void:
	quien = nuevo_quien
	golpe = nuevo_golpe
	_queda = duracion
	_al_acertar = al_acertar


func guardar(angulo: float) -> void:
	guardia = true
	_vuelta = angulo


func _ready() -> void:
	# Por turnos, para que una cuadrilla no salga toda igual.
	_turno = (_turno + 1) % aspectos.size()
	sprite.sprite_frames = aspectos[_turno]
	confeti.play()


func _physics_process(delta: float) -> void:
	if se_va:
		return
	_queda -= delta
	_espera_busqueda -= delta
	_espera_golpe -= delta
	if _queda <= 0.0:
		irse()
		return
	if _espera_busqueda <= 0.0 or not is_instance_valid(_objetivo) or _objetivo.vida.actual <= 0:
		_espera_busqueda = 0.3
		_objetivo = ZonaDano.mas_cercana(get_tree(), global_position, vista)

	var destino := Vector2.ZERO
	var cerca := 0.0
	if guardia:
		var protegido := get_tree().get_first_node_in_group("jugador") as Node2D
		_vuelta += delta * 1.8
		destino = protegido.global_position + Vector2.from_angle(_vuelta) * Vector2(26, 18)
		cerca = 2.0
	elif _objetivo:
		destino = _objetivo.global_position + Vector2(0, 8)
		cerca = alcance
	else:
		# Sin nadie a quien pegar, acompaña al jugador.
		var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
		destino = jugador.global_position if jugador else global_position
		cerca = 30.0

	var hacia := global_position.direction_to(destino)
	var distancia := global_position.distance_to(destino)
	velocity = hacia * velocidad if distancia > cerca else Vector2.ZERO
	velocity += _separarse() * 60.0
	move_and_slide()
	_pintar(hacia, distancia > cerca)
	if _objetivo and _espera_golpe <= 0.0:
		var al_objetivo := _objetivo.global_position + Vector2(0, 8) - global_position
		if al_objetivo.length() <= alcance + 2.0:
			_golpear(al_objetivo.normalized())


func _golpear(hacia: Vector2) -> void:
	_espera_golpe = entre_golpes
	var animacion := create_tween()
	var sitio := Vector2(0, -15)
	animacion.tween_property(sprite, "position", sitio - hacia * 2.0, 0.06)
	animacion.tween_property(sprite, "position", sitio + hacia * 7.0, 0.07)
	animacion.tween_callback(_dar)
	animacion.tween_property(sprite, "position", sitio, 0.14)


func _dar() -> void:
	if se_va or not is_instance_valid(_objetivo):
		return
	if _objetivo.recibir(golpe, global_position) and _al_acertar.is_valid():
		_al_acertar.call(golpe, false)


func _separarse() -> Vector2:
	var empuje := Vector2.ZERO
	for nodo in get_tree().get_nodes_in_group("vecinos_aliados"):
		var otro := nodo as Node2D
		if otro != self and otro.global_position.distance_to(global_position) < 16.0:
			empuje += otro.global_position.direction_to(global_position)
	return empuje.limit_length(1.0)


func _pintar(hacia: Vector2, andando: bool) -> void:
	_hacia = "lado"
	if absf(hacia.y) > absf(hacia.x):
		_hacia = "abajo" if hacia.y > 0.0 else "arriba"
	sprite.flip_h = _hacia == "lado" and hacia.x < 0.0
	sprite.play(("andar_" if andando else "quieto_") + _hacia)
	# Parpadea cuando le queda poco.
	sprite.modulate.a = 0.5 if _queda < 0.8 and fmod(_queda, 0.2) < 0.1 else 1.0


func irse() -> void:
	if se_va:
		return
	se_va = true
	anillo.hide()
	sprite.hide()
	if golpe_al_irse:
		_estallar()
	confeti.show()
	confeti.play()
	await confeti.animation_finished
	queue_free()


func _estallar() -> void:
	var traca: Estallido = estallido.instantiate()
	traca.position = position
	traca.preparar(golpe_al_irse, _al_acertar)
	add_sibling.call_deferred(traca)
