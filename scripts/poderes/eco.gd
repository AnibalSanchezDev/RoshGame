class_name Eco
extends Node2D
## Silueta que repite el último ataque del jugador.

@onready var sprite: Sprite2D = $Sprite
@onready var golpe_cuerpo: GolpeCuerpo = $GolpeCuerpo

var _que: Repeticion
var _espera := 1.0
var _al_acertar: Callable
var _tiempo := 0.0
var _lanzado := false
var _fin := 0.0


func preparar(que: Repeticion, espera: float, al_acertar: Callable) -> void:
	_que = que
	_espera = espera
	_al_acertar = al_acertar
	position = que.origen


func _ready() -> void:
	sprite.texture = _que.textura
	sprite.flip_h = _que.volteado
	golpe_cuerpo.acertado.connect(func(_zona: ZonaDano) -> void:
		if _al_acertar.is_valid():
			_al_acertar.call(_que.ataque.golpe, true))


func _physics_process(delta: float) -> void:
	_tiempo += delta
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


func _lanzar() -> void:
	_lanzado = true
	_tiempo = 0.0
	if _que.ataque:
		_fin = _que.ataque.duracion()
		golpe_cuerpo.empezar(_que.ataque, _que.direccion)
	else:
		_fin = 0.3
		_que.accion.ejecutar(self, _que.origen, _que.direccion, _al_acertar)
