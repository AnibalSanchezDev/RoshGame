class_name Farolero
extends Enemigo
## Lanza farolillos en arco que dejan un charco de fuego. Huye si te acercas.

enum Estado { MOVERSE, LANZAR }

## De dónde sale el farolillo, desde los pies.
const MANO := Vector2(22, -7)

@export var golpe: Golpe
@export var farolillo: PackedScene
@export var huye_a := 65.0
@export var se_acerca_a := 140.0
@export var entre_lanzamientos := 1.9
## Lo que tarda en soltarlo y lo que dura el lanzamiento entero.
@export var suelta_a := 0.58
@export var lanzar_duracion := 1.04

var estado := Estado.MOVERSE
var _ha_soltado := false


func _pensar(_delta: float) -> void:
	match estado:
		Estado.MOVERSE:
			_moverse()
		Estado.LANZAR:
			if _tiempo >= suelta_a and not _ha_soltado:
				_ha_soltado = true
				_lanzar()
			if _tiempo >= lanzar_duracion:
				_cambiar(Estado.MOVERSE, "quieto")


func _moverse() -> void:
	var hacia := punto_objetivo() - global_position
	var distancia := hacia.length()
	if distancia < huye_a:
		andar_hacia(-hacia.normalized(), 1.25)
	elif distancia > se_acerca_a:
		andar_hacia(hacia.normalized())
	else:
		encarar(hacia.normalized())
		animar("mareo" if esta_mareado() else "quieto")
	if _tiempo >= entre_lanzamientos and distancia < se_acerca_a + 30.0:
		_ha_soltado = false
		encarar(hacia.normalized())
		_cambiar(Estado.LANZAR, "lanzar")


func _lanzar() -> void:
	var nuevo: Farolillo = farolillo.instantiate()
	var mano := MANO * Vector2(-1, 1) if sprite.flip_h else MANO
	nuevo.preparar(global_position + mano, punto_objetivo(), golpe, capas_objetivo(), zona_dano)
	add_sibling(nuevo)


func _cambiar(nuevo: Estado, animacion: StringName) -> void:
	estado = nuevo
	_tiempo = 0.0
	hacer(animacion)
