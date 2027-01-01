class_name Eco
extends Node2D
## Silueta que repite el último ataque del jugador, al rato o cuando se le acercan.

## A qué distancia salta si está plantada.
const ALERTA := 42.0

@onready var sprite: Sprite2D = $Sprite
@onready var golpe_cuerpo: GolpeCuerpo = $GolpeCuerpo

var _que: Repeticion
var _espera := 1.0
var _al_acertar: Callable
var _tiempo := 0.0
var _lanzado := false
var _fin := 0.0
var _plantado := 0.0


func preparar(que: Repeticion, espera: float, al_acertar: Callable) -> void:
	_que = que
	_espera = espera
	_al_acertar = al_acertar
	position = que.origen


## Se queda esperando a que se acerque un enemigo, como mucho esos segundos.
func plantar(segundos: float) -> void:
	_plantado = segundos


func _ready() -> void:
	queue_redraw()
	sprite.texture = _que.textura
	sprite.flip_h = _que.volteado
	golpe_cuerpo.acertado.connect(func(_zona: ZonaDano) -> void:
		if _al_acertar.is_valid():
			_al_acertar.call(_que.ataque.golpe, true))


func _physics_process(delta: float) -> void:
	_tiempo += delta
	if not _lanzado and _plantado > 0.0:
		_vigilar()
		return
	if not _lanzado:
		# Parpadea cada vez más claro hasta que repite el ataque.
		var parte := _tiempo / _espera
		sprite.modulate.a = 0.25 + 0.5 * parte + 0.1 * sin(_tiempo * 18.0)
		if _tiempo >= _espera:
			_lanzar()
		return
	if _que.ataque:
		golpe_cuerpo.avanzar(_tiempo)
	sprite.modulate.a = 0.9 * (1.0 - _tiempo / _fin)
	if _tiempo >= _fin:
		queue_free()


func _vigilar() -> void:
	sprite.modulate.a = 0.45 + 0.1 * sin(_tiempo * 4.0)
	if _tiempo >= _plantado:
		queue_free()
		return
	# Un momento para apartarse de donde se planta.
	if _tiempo < 0.3:
		return
	var cerca := ZonaDano.mas_cercana(get_tree(), global_position + Jugador.CENTRO, ALERTA)
	if cerca:
		_que = _que.potenciada(1.0)
		_que.direccion = global_position.direction_to(cerca.global_position - Jugador.CENTRO)
		_lanzar()


func _lanzar() -> void:
	_lanzado = true
	_tiempo = 0.0
	queue_redraw()
	if _que.ataque:
		_fin = _que.ataque.duracion()
		golpe_cuerpo.empezar(_que.ataque, _que.direccion)
	else:
		_fin = 0.3
		_que.accion.ejecutar(self, _que.origen, _que.direccion, _al_acertar)


## Plantado, un aro en el suelo enseña hasta dónde vigila.
func _draw() -> void:
	if _plantado <= 0.0 or _lanzado:
		return
	for i in 40:
		if i % 4 < 2:
			var punto := Vector2.from_angle(TAU * i / 40.0) * Vector2(ALERTA, ALERTA * 0.6)
			draw_rect(Rect2(punto.round(), Vector2(2, 1)), Color("6fd6cf", 0.8))
