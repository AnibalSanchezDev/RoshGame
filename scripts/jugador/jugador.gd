class_name Jugador
extends CharacterBody2D
## Moverse, esquivar, atacar y usar los dos poderes de su dios.

signal ha_atacado
signal ha_esquivado
signal caido

enum Estado { LIBRE, ATACANDO, PODER, ESQUIVANDO, HERIDO, CAIDO }
## Cómo se apuntan los ataques a distancia. Será una opción de los ajustes.
enum Apuntado { MAS_CERCANO, LIBRE, AL_FRENTE }

## Al jurarle, da su arma y sus poderes.
@export var dios: Dios:
	set(nuevo):
		dios = nuevo
		if is_node_ready():
			recibir_dones()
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
## Lo que se queda quieto al usar un poder.
const PODER_DURACION := 0.2

var estado := Estado.LIBRE
## Hacia dónde mira, en una de las ocho direcciones.
var frente := Vector2.DOWN
## Lo arrastra algo de fuera, como el campo rojo.
var corriente := Vector2.ZERO
## Lo último que ha lanzado, para el poder Recuerdo.
var ultimo: Repeticion
## Las que lleva en esta partida, una por poder como mucho.
var mejoras: Array[Mejora] = []
## Si hay algo delante con lo que tratar, el botón de atacar lo usa.
var interactuar := Callable()
## En la taberna no se pelea.
var desarmado := false
## Probabilidad de que un ataque del arma haga el doble.
var golpe_doble := 0.0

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
var _quiere_poder := 0.0
var _poder_pedido := 0
var _proxima_estela := 0.0
var _temblor := 0.0
var _usa_mando := false
var _sordo := 0.0

@onready var vida: Vida = $Vida
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var golpe_cuerpo: GolpeCuerpo = $GolpeCuerpo
@onready var en_mano: Sprite2D = $EnMano
@onready var carga: CargaPoderes = $CargaPoderes
@onready var camara: Camera2D = $Camara


func _ready() -> void:
	en_mano.hide()
	vida.golpeada.connect(_al_recibir_golpe)
	vida.agotada.connect(_al_agotarse)
	vida.parar_golpe = _parar_golpe
	golpe_cuerpo.acertado.connect(func(_zona: ZonaDano) -> void:
		_al_acertar(_ataque.golpe, true, _ataque.energia))
	if dios:
		recibir_dones()


## Vuelve al arma y los poderes de su dios, sin mejoras.
func recibir_dones() -> void:
	mejoras.clear()
	ultimo = null
	if dios == null:
		arma = null
		carga.poner([])
		return
	arma = dios.arma
	carga.poner(dios.poderes)


func mejorar(mejora: Mejora) -> void:
	mejoras.append(mejora)
	carga.cambiar(dios.poderes.find(mejora.poder), mejora.aplicada())


## Las de su dios para los poderes que aún no ha mejorado.
func mejoras_posibles() -> Array[Mejora]:
	return dios.mejoras.filter(func(mejora: Mejora) -> bool:
		return not mejoras.any(func(puesta: Mejora) -> bool: return puesta.poder == mejora.poder))


## Olvida los botones recién pulsados, por ejemplo al cerrar un menú.
func olvidar_botones() -> void:
	_sordo = 0.15
	_quiere_atacar = 0.0
	_quiere_esquivar = 0.0
	_quiere_poder = 0.0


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
		Estado.PODER:
			velocity = Vector2.ZERO
			if not _intentar_esquivar() and _tiempo >= PODER_DURACION:
				_cambiar(Estado.LIBRE)
		Estado.ESQUIVANDO:
			_seguir_esquiva()
		Estado.HERIDO:
			velocity = velocity.move_toward(Vector2.ZERO, 900.0 * delta)
			if _tiempo >= herido_duracion:
				_cambiar(Estado.LIBRE)
		Estado.CAIDO:
			velocity = Vector2.ZERO

	vida.invulnerable = estado == Estado.ESQUIVANDO or _inmune > 0.0
	# La esquiva se libra de la corriente.
	var arrastre := Vector2.ZERO if estado in [Estado.ESQUIVANDO, Estado.CAIDO] else corriente
	velocity += arrastre
	move_and_slide()
	velocity -= arrastre
	_pintar(delta)


## Vuelve a empezar en ese punto con toda la vida.
func revivir(punto: Vector2) -> void:
	position = punto
	velocity = Vector2.ZERO
	frente = Vector2.DOWN
	_inmune = inmunidad
	vida.llenar()
	carga.reiniciar()
	ultimo = null
	_cambiar(Estado.LIBRE)


func _leer_botones(delta: float) -> void:
	_quiere_atacar -= delta
	_quiere_esquivar -= delta
	_quiere_poder -= delta
	_sordo -= delta
	if _sordo > 0.0:
		return
	if Input.is_action_just_pressed("atacar"):
		if interactuar.is_valid() and estado == Estado.LIBRE:
			interactuar.call()
			return
		if not desarmado:
			_quiere_atacar = MEMORIA_BOTON
	if Input.is_action_just_pressed("esquivar"):
		_quiere_esquivar = MEMORIA_BOTON
	for i in 2:
		if not desarmado and Input.is_action_just_pressed("poder_%d" % (i + 1)):
			_quiere_poder = MEMORIA_BOTON
			_poder_pedido = i


func _direccion_pulsada() -> Vector2:
	return Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")


func _mirar_hacia(direccion: Vector2) -> void:
	if direccion != Vector2.ZERO:
		frente = Vector2.from_angle(snappedf(direccion.angle(), PI / 4.0))


func _cambiar(nuevo: Estado) -> void:
	estado = nuevo
	_tiempo = 0.0
	if nuevo != Estado.ATACANDO:
		golpe_cuerpo.terminar()
		en_mano.hide()


func _mover() -> void:
	var direccion := _direccion_pulsada()
	_mirar_hacia(direccion)
	velocity = direccion * velocidad
	if _intentar_esquivar():
		return
	if _intentar_poder():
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
	if randf() < golpe_doble:
		_ataque = _ataque.potenciado(2.0)
	_lanzado = false
	if _ataque.accion and not _ataque.siempre_al_frente:
		_punteria = _apuntar()
		_mirar_hacia(_punteria)
	else:
		_punteria = frente
	_paso_cadena = (_paso_cadena + 1) % arma.ataques.size()
	_cadena_restante = _ataque.duracion() + arma.margen_cadena
	_cambiar(Estado.ATACANDO)

	golpe_cuerpo.terminar()
	en_mano.texture = _ataque.en_mano
	en_mano.visible = _ataque.en_mano != null
	if _ataque.accion == null:
		golpe_cuerpo.empezar(_ataque, frente)
	ha_atacado.emit()


func _seguir_ataque() -> void:
	# Esquivar corta el ataque en cualquier momento.
	if _intentar_esquivar():
		return
	if not _lanzado and _tiempo >= _ataque.preparacion:
		_lanzado = true
		_recordar(_ataque.accion, null if _ataque.accion else _ataque, _punteria)
		if _ataque.accion:
			_ataque.accion.ejecutar(self, position, _punteria, _al_acertar.bind(_ataque.energia))
	if _ataque.accion:
		# Al lanzar se sigue andando, pero más despacio.
		velocity = _direccion_pulsada() * velocidad * 0.45
	else:
		golpe_cuerpo.avanzar(_tiempo)
		var golpeando := _tiempo >= _ataque.preparacion and _tiempo < _ataque.preparacion + _ataque.activo
		velocity = frente * _ataque.avance if golpeando else Vector2.ZERO
	if _tiempo >= _ataque.duracion():
		if _intentar_poder():
			return
		if _quiere_atacar > 0.0:
			_empezar_ataque()
		else:
			_cambiar(Estado.LIBRE)


# --- Poderes ---

func _intentar_poder() -> bool:
	if _quiere_poder <= 0.0 or _poder_pedido >= carga.poderes.size():
		return false
	_quiere_poder = 0.0
	var poder := carga.poderes[_poder_pedido]
	if not carga.listo(_poder_pedido) or not poder.accion.disponible(self):
		carga.fallido.emit(_poder_pedido)
		return false
	_mirar_hacia(_direccion_pulsada())
	var hacia := _apuntar() if poder.accion is AccionZona or poder.accion is AccionProyectil else frente
	_mirar_hacia(hacia)
	carga.gastar(_poder_pedido)
	_cambiar(Estado.PODER)
	# Los poderes no dan energía: solo las armas.
	poder.accion.ejecutar(self, position, hacia, _al_acertar.bind(0.0))
	if not poder.accion is AccionRepetir:
		_recordar(poder.accion, null, hacia)
	return true


func _recordar(accion: Accion, ataque: Ataque, direccion: Vector2) -> void:
	ultimo = Repeticion.new()
	ultimo.accion = accion
	ultimo.ataque = ataque
	ultimo.origen = position
	ultimo.direccion = direccion
	ultimo.textura = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	ultimo.volteado = sprite.flip_h


# --- Puntería y golpes dados ---

func _apuntar() -> Vector2:
	match apuntado:
		Apuntado.MAS_CERCANO:
			var objetivo := ZonaDano.mas_cercana(get_tree(), global_position + CENTRO, alcance_apuntado)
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


func _al_acertar(golpe: Golpe, se_nota: bool, energia: float) -> void:
	carga.ganar(energia)
	if se_nota:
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


## Un vecino de guardia se lleva el golpe y se va.
func _parar_golpe() -> bool:
	for nodo in get_tree().get_nodes_in_group("vecinos_aliados"):
		var vecino := nodo as Vecino
		if vecino.guardia and not vecino.se_va:
			vecino.irse()
			_inmune = 0.5
			return true
	return false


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
			sprite.play(("andar_" if _direccion_pulsada() != Vector2.ZERO else "quieto_") + hacia)
		Estado.ATACANDO, Estado.PODER, Estado.ESQUIVANDO:
			sprite.animation = "andar_" + hacia
			sprite.pause()
			sprite.frame = 1 if estado == Estado.ESQUIVANDO else 0
		_:
			sprite.play("quieto_" + hacia)

	var material_sprite: ShaderMaterial = sprite.material
	material_sprite.set_shader_parameter("cantidad", 1.0 if estado == Estado.HERIDO else 0.0)
	# Un brillo turquesa al usar un poder.
	material_sprite.set_shader_parameter("color", Color("6fd6cf") if estado == Estado.PODER else Color("e4e9f4"))
	if estado == Estado.PODER:
		material_sprite.set_shader_parameter("cantidad", 0.7 * (1.0 - _tiempo / PODER_DURACION))
	en_mano.position = Vector2(-9.0 if sprite.flip_h else 9.0, -16.0)
	sprite.modulate.a = 1.0
	if estado == Estado.CAIDO:
		sprite.modulate.a = maxf(1.0 - _tiempo * 2.0, 0.0)
	elif _inmune > 0.0 and estado != Estado.HERIDO:
		sprite.modulate.a = 0.35 if fmod(_inmune, 0.16) < 0.08 else 1.0

	_temblor = move_toward(_temblor, 0.0, 14.0 * delta)
	camara.offset = Vector2(randf_range(-_temblor, _temblor), randf_range(-_temblor, _temblor)).round()
