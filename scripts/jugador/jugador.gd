class_name Jugador
extends CharacterBody2D
## Moverse, esquivar y atacar.

signal ha_atacado
signal ha_esquivado
signal caido

enum Estado { LIBRE, ATACANDO, ESQUIVANDO, HERIDO, CAIDO }
## Cómo se apuntan los ataques a distancia. Será una opción de los ajustes.
enum Apuntado { MAS_CERCANO, LIBRE, AL_FRENTE }

@export var arma: Arma:
	set(nueva):
		arma = nueva
		_paso_cadena = 0
@export var apuntado := Apuntado.MAS_CERCANO
## Hasta dónde busca al enemigo más cercano.
@export var alcance_apuntado := 140.0

@export_group("Movimiento")
@export var velocidad := 85.0

@export_group("Esquiva")
@export var esquiva_velocidad := 250.0
@export var esquiva_duracion := 0.24
@export var esquiva_recarga := 0.3

@export_group("Al recibir un golpe")
@export var herido_duracion := 0.18
@export var inmunidad := 0.9

## Si pulsas un botón un poco antes de tiempo, se recuerda este rato.
const MEMORIA_BOTON := 0.16
const CENTRO := Vector2(0, -8)

var estado := Estado.LIBRE
## Hacia dónde mira, en una de las ocho direcciones.
var frente := Vector2.DOWN

var _tiempo := 0.0
var _ataque: Ataque
var _lanzado := false
var _punteria := Vector2.DOWN
var _paso_cadena := 0
var _cadena_restante := 0.0
var _esquiva_espera := 0.0
var _inmune := 0.0
var _quiere_atacar := 0.0
var _quiere_esquivar := 0.0
var _proxima_estela := 0.0
var _temblor := 0.0
var _usa_mando := false

@onready var vida: Vida = $Vida
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var efecto: AnimatedSprite2D = $Efecto
@onready var zona_golpe: ZonaGolpe = $ZonaGolpe
@onready var forma_golpe: CircleShape2D = $ZonaGolpe/Forma.shape
@onready var camara: Camera2D = $Camara


func _ready() -> void:
	efecto.hide()
	vida.golpeada.connect(_al_recibir_golpe)
	vida.agotada.connect(_al_agotarse)
	zona_golpe.acertado.connect(func(_zona: ZonaDano) -> void: _notar_golpe(_ataque.golpe))


func _input(evento: InputEvent) -> void:
	if evento is InputEventJoypadButton or evento is InputEventJoypadMotion:
		_usa_mando = true
	elif evento is InputEventKey or evento is InputEventMouse:
		_usa_mando = false


func _physics_process(delta: float) -> void:
	_tiempo += delta
	_cadena_restante -= delta
	_esquiva_espera -= delta
	_inmune -= delta
	_leer_botones(delta)

	match estado:
		Estado.LIBRE:
			_mover()
		Estado.ATACANDO:
			_seguir_ataque()
		Estado.ESQUIVANDO:
			_seguir_esquiva()
		Estado.HERIDO:
			velocity = velocity.move_toward(Vector2.ZERO, 900.0 * delta)
			if _tiempo >= herido_duracion:
				_cambiar(Estado.LIBRE)
		Estado.CAIDO:
			velocity = Vector2.ZERO

	vida.invulnerable = estado == Estado.ESQUIVANDO or _inmune > 0.0
	move_and_slide()
	_pintar(delta)


## Vuelve a empezar en ese punto con toda la vida.
func revivir(punto: Vector2) -> void:
	position = punto
	velocity = Vector2.ZERO
	frente = Vector2.DOWN
	_inmune = inmunidad
	vida.llenar()
	_cambiar(Estado.LIBRE)


func _leer_botones(delta: float) -> void:
	_quiere_atacar -= delta
	_quiere_esquivar -= delta
	if Input.is_action_just_pressed("atacar"):
		_quiere_atacar = MEMORIA_BOTON
	if Input.is_action_just_pressed("esquivar"):
		_quiere_esquivar = MEMORIA_BOTON


func _direccion_pulsada() -> Vector2:
	return Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")


func _mirar_hacia(direccion: Vector2) -> void:
	if direccion != Vector2.ZERO:
		frente = Vector2.from_angle(snappedf(direccion.angle(), PI / 4.0))


func _cambiar(nuevo: Estado) -> void:
	estado = nuevo
	_tiempo = 0.0
	if nuevo != Estado.ATACANDO:
		zona_golpe.desactivar()
		efecto.hide()


func _mover() -> void:
	var direccion := _direccion_pulsada()
	_mirar_hacia(direccion)
	velocity = direccion * velocidad
	if _intentar_esquivar():
		return
	if _quiere_atacar > 0.0:
		_empezar_ataque()


# --- Esquiva ---

func _intentar_esquivar() -> bool:
	if _quiere_esquivar <= 0.0 or _esquiva_espera > 0.0:
		return false
	_quiere_esquivar = 0.0
	_mirar_hacia(_direccion_pulsada())
	_proxima_estela = 0.0
	_cambiar(Estado.ESQUIVANDO)
	ha_esquivado.emit()
	return true


func _seguir_esquiva() -> void:
	# Sale fuerte y frena al final.
	var avance := _tiempo / esquiva_duracion
	velocity = frente * esquiva_velocidad * (1.0 - 0.6 * avance * avance)
	if _tiempo >= _proxima_estela:
		_proxima_estela += 0.045
		_dejar_estela()
	if _tiempo >= esquiva_duracion:
		_esquiva_espera = esquiva_recarga
		_cambiar(Estado.LIBRE)


func _dejar_estela() -> void:
	var copia := Sprite2D.new()
	copia.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	copia.flip_h = sprite.flip_h
	copia.offset = sprite.position
	copia.position = position
	# El mismo destello de los golpes, pero en turquesa y semitransparente.
	var material_copia: ShaderMaterial = sprite.material.duplicate()
	material_copia.set_shader_parameter("color", Color("6fd6cf"))
	material_copia.set_shader_parameter("cantidad", 0.8)
	copia.material = material_copia
	copia.modulate.a = 0.6
	add_sibling(copia)
	var fundido := copia.create_tween()
	fundido.tween_property(copia, "modulate:a", 0.0, 0.22)
	fundido.tween_callback(copia.queue_free)


# --- Ataque ---

func _empezar_ataque() -> void:
	if _cadena_restante <= 0.0:
		_paso_cadena = 0
	_quiere_atacar = 0.0
	_mirar_hacia(_direccion_pulsada())
	_ataque = arma.ataques[_paso_cadena]
	_lanzado = false
	if _ataque.proyectil:
		_punteria = _apuntar()
		_mirar_hacia(_punteria)
	_paso_cadena = (_paso_cadena + 1) % arma.ataques.size()
	_cadena_restante = _ataque.duracion() + arma.margen_cadena
	_cambiar(Estado.ATACANDO)

	zona_golpe.desactivar()
	zona_golpe.position = CENTRO + frente * _ataque.alcance
	forma_golpe.radius = _ataque.radio
	if _ataque.proyectil:
		efecto.hide()
	else:
		_orientar_efecto()
	ha_atacado.emit()


func _orientar_efecto() -> void:
	# Hay un dibujo recto y otro en diagonal; los demás salen girando 90 grados,
	# que no deforma los píxeles.
	var octavo := 0 if _ataque.giro else posmod(roundi(frente.angle() / (PI / 4.0)), 8)
	var diagonal := octavo % 2
	efecto.animation = _ataque.animacion if _ataque.giro else StringName(
		"%s_%s" % [_ataque.animacion, "diagonal" if diagonal else "recto"])
	efecto.rotation = (octavo - diagonal) * PI / 4.0
	efecto.z_index = -1 if frente.y < -0.5 else 0
	efecto.frame = 0
	efecto.show()


func _seguir_ataque() -> void:
	# Esquivar corta el ataque en cualquier momento.
	if _intentar_esquivar():
		return
	if _ataque.proyectil:
		_seguir_lanzamiento()
	else:
		_seguir_golpe()
	if _tiempo >= _ataque.duracion():
		if _quiere_atacar > 0.0:
			_empezar_ataque()
		else:
			_cambiar(Estado.LIBRE)


func _seguir_golpe() -> void:
	var a := _ataque
	var fin_activo := a.preparacion + a.activo
	var total := efecto.sprite_frames.get_frame_count(efecto.animation)
	if _tiempo < a.preparacion:
		velocity = Vector2.ZERO
		efecto.frame = 0
	elif _tiempo < fin_activo:
		if zona_golpe.esta_libre():
			zona_golpe.activar(a.golpe)
		velocity = frente * a.avance
		var parte := (_tiempo - a.preparacion) / a.activo
		efecto.frame = 1 + int(parte * (total - 3))
	else:
		zona_golpe.desactivar()
		velocity = Vector2.ZERO
		var parte := (_tiempo - fin_activo) / a.recuperacion
		efecto.frame = mini(total - 2 + int(parte * 2.0), total - 1)


func _seguir_lanzamiento() -> void:
	# Al lanzar se sigue andando, pero más despacio.
	velocity = _direccion_pulsada() * velocidad * 0.45
	if _lanzado or _tiempo < _ataque.preparacion:
		return
	_lanzado = true
	var golpe := _ataque.golpe
	var proyectil: Proyectil = _ataque.proyectil.instantiate()
	proyectil.position = position + _punteria * 6.0
	proyectil.lanzar(_punteria, golpe)
	add_sibling(proyectil)
	proyectil.zona_golpe.acertado.connect(func(_zona: ZonaDano) -> void: _notar_golpe(golpe))


func _apuntar() -> Vector2:
	match apuntado:
		Apuntado.MAS_CERCANO:
			var objetivo := _objetivo_cercano()
			if objetivo:
				return global_position.direction_to(objetivo.global_position - CENTRO)
		Apuntado.LIBRE:
			if _usa_mando:
				var stick := Input.get_vector("apuntar_izquierda", "apuntar_derecha", "apuntar_arriba", "apuntar_abajo")
				if stick != Vector2.ZERO:
					return stick.normalized()
			else:
				return (global_position + CENTRO).direction_to(get_global_mouse_position())
	return frente


func _objetivo_cercano() -> ZonaDano:
	var mejor: ZonaDano = null
	var distancia := alcance_apuntado
	for nodo in get_tree().get_nodes_in_group("objetivos"):
		var zona := nodo as ZonaDano
		if zona.vida.actual <= 0:
			continue
		var d := global_position.distance_to(zona.global_position - CENTRO)
		if d < distancia:
			distancia = d
			mejor = zona
	return mejor


func _notar_golpe(golpe: Golpe) -> void:
	_temblor = maxf(_temblor, 1.0 + golpe.dano * 0.5)
	_congelar(0.03 + 0.02 * golpe.dano)


## Detiene el juego un instante para que el golpe se note.
func _congelar(segundos: float) -> void:
	if Engine.time_scale < 1.0:
		return
	Engine.time_scale = 0.05
	await get_tree().create_timer(segundos, true, false, true).timeout
	Engine.time_scale = 1.0


# --- Recibir golpes ---

func _al_recibir_golpe(golpe: Golpe, direccion: Vector2) -> void:
	_inmune = inmunidad
	_temblor = 3.0
	_cambiar(Estado.HERIDO)
	velocity = direccion * golpe.empuje
	_congelar(0.07)


func _al_agotarse() -> void:
	_cambiar(Estado.CAIDO)
	caido.emit()


# --- Aspecto ---

func _pintar(delta: float) -> void:
	var hacia := "lado"
	if absf(frente.x) < 0.5:
		hacia = "abajo" if frente.y > 0.0 else "arriba"
	sprite.flip_h = hacia == "lado" and frente.x < 0.0

	match estado:
		Estado.LIBRE:
			sprite.play(("andar_" if velocity != Vector2.ZERO else "quieto_") + hacia)
		Estado.ATACANDO, Estado.ESQUIVANDO:
			sprite.animation = "andar_" + hacia
			sprite.pause()
			sprite.frame = 1 if estado == Estado.ESQUIVANDO else 0
		_:
			sprite.play("quieto_" + hacia)

	var material_sprite: ShaderMaterial = sprite.material
	material_sprite.set_shader_parameter("cantidad", 1.0 if estado == Estado.HERIDO else 0.0)
	sprite.modulate.a = 1.0
	if estado == Estado.CAIDO:
		sprite.modulate.a = maxf(1.0 - _tiempo * 2.0, 0.0)
	elif _inmune > 0.0 and estado != Estado.HERIDO:
		sprite.modulate.a = 0.35 if fmod(_inmune, 0.16) < 0.08 else 1.0

	_temblor = move_toward(_temblor, 0.0, 14.0 * delta)
	camara.offset = Vector2(randf_range(-_temblor, _temblor), randf_range(-_temblor, _temblor)).round()
