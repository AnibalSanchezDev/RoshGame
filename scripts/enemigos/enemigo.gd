class_name Enemigo
extends CharacterBody2D
## Lo común a los vecinos sin memoria. Al vencerlos despiertan, no mueren.
## Cada tipo hereda de este script y decide qué hace en _pensar().

signal despertado(enemigo: Enemigo)

@export var velocidad := 50.0
## Cuánto le aparta un golpe. Con 0 no se mueve.
@export var peso_empuje := 1.0
## Los jefes no se marean con Resaca.
@export var resiste_mareo := false
## Cuánto se ilumina al recibir un golpe. En uno grande, menos.
@export_range(0.0, 1.0) var fuerza_destello := 1.0

@onready var vida: Vida = $Vida
@onready var mareo: Mareo = $Mareo
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var zona_dano: ZonaDano = $ZonaDano
@onready var zona_golpe: ZonaGolpe = get_node_or_null("ZonaGolpe")

var despierto := false
## Cuánto más rápido va. Lo sube la tamborilera.
var ritmo := 1.0

var _aparece := 0.5
var _empuje := Vector2.ZERO
var _destello := 0.0
## Mientras dura, enseña que le ha dolido en vez de andar o estar quieto.
var _dolido := 0.0
var _tiempo := 0.0


func _ready() -> void:
	sprite.modulate.a = 0.0
	vida.invulnerable = true
	vida.golpeada.connect(_al_recibir_golpe)
	vida.agotada.connect(despertar)


func _physics_process(delta: float) -> void:
	_destello = maxf(_destello - delta, 0.0)
	_dolido = maxf(_dolido - delta, 0.0)
	(sprite.material as ShaderMaterial).set_shader_parameter("cantidad", fuerza_destello if _destello > 0.0 else 0.0)
	if despierto:
		return
	if _aparece > 0.0:
		_aparece -= delta
		sprite.modulate.a = clampf(1.0 - _aparece / 0.5, 0.0, 1.0)
		vida.invulnerable = _aparece > 0.0
		return
	ritmo = Tamborilera.ritmo_en(self)
	sprite.speed_scale = ritmo
	if zona_golpe:
		zona_golpe.capas = capas_objetivo()
	velocity = Vector2.ZERO
	_tiempo += delta * ritmo
	_pensar(delta * ritmo)
	velocity += _empuje
	_empuje = _empuje.move_toward(Vector2.ZERO, 500.0 * delta)
	move_and_slide()
	_tras_moverse()


## Qué hace en cada fotograma. Aquí se decide la velocidad.
func _pensar(_delta: float) -> void:
	pass


func _tras_moverse() -> void:
	pass


func esta_mareado() -> bool:
	return mareo.activo and not resiste_mareo


## Mareado, ataca a los demás enemigos en vez de al jugador.
func capas_objetivo() -> int:
	return ZonaGolpe.CAPA_ENEMIGOS if esta_mareado() else ZonaGolpe.CAPA_JUGADOR


## Dónde está a quien quiere atacar.
func punto_objetivo() -> Vector2:
	if esta_mareado():
		var otro := ZonaDano.mas_cercana(get_tree(), zona_dano.global_position, 400.0, zona_dano)
		if otro:
			return otro.global_position + Vector2(0, 8)
	var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
	return jugador.global_position if jugador else global_position


## Camina hacia una dirección, torcido si está mareado.
func andar_hacia(direccion: Vector2, rapidez := 1.0) -> void:
	if esta_mareado():
		direccion = direccion.rotated(sin(Time.get_ticks_msec() * 0.006) * 0.9)
	# Si algo le corta el paso, lo rodea.
	if get_slide_collision_count() > 0:
		var pared := get_slide_collision(0).get_normal()
		if pared.dot(direccion) < -0.5:
			var lado := pared.orthogonal()
			direccion = lado if lado.dot(direccion) >= 0.0 else -lado
	velocity = (direccion + _separarse()) * velocidad * rapidez * ritmo
	animar("andar")


## Para andar o estar quieto: deja ver antes la animación de dolor.
func animar(animacion: StringName) -> void:
	if _dolido <= 0.0:
		sprite.play(animacion)


func _separarse() -> Vector2:
	var aparte := Vector2.ZERO
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		var otro := nodo as Enemigo
		if otro != self and not otro.despierto and otro.global_position.distance_to(global_position) < 24.0:
			aparte += otro.global_position.direction_to(global_position)
	return aparte.limit_length(0.8)


func _al_recibir_golpe(golpe: Golpe, direccion: Vector2) -> void:
	if golpe.dano == 0:
		return
	_destello = 0.07
	_empuje = direccion * golpe.empuje * peso_empuje
	# No corta un aviso ni un ataque: solo se ve si estaba andando o quieto.
	if sprite.animation in [&"andar", &"quieto", &"golpeado"]:
		_dolido = 0.33
		sprite.play("golpeado")
		sprite.set_frame_and_progress(0, 0.0)


## Recupera la memoria: deja de atacar y se marcha.
func despertar() -> void:
	if despierto:
		return
	despierto = true
	vida.invulnerable = true
	mareo.quitar()
	zona_dano.remove_from_group("objetivos")
	if zona_golpe:
		zona_golpe.desactivar()
	sprite.modulate.a = 1.0
	sprite.speed_scale = 1.0
	sprite.play("despertar")
	sprite.animation_finished.connect(sprite.play.bind("despierto"))
	despertado.emit(self)
	_irse()


func _irse() -> void:
	await get_tree().create_timer(2.2).timeout
	var fundido := create_tween()
	fundido.tween_property(sprite, "modulate:a", 0.0, 0.5)
	fundido.tween_callback(queue_free)
