class_name Pregonero
extends Enemigo
## Jefe de la demo. Toca la campana, que lanza ondas con huecos, y entre onda y
## onda embiste. A media vida, cada campanada hace que el campo atraiga o empuje,
## y acuden danzantes.

signal segunda_parte
signal pide_ayuda

enum Estado { PASEO, CAMPANA, AVISO_EMBESTIDA, EMBESTIDA, CANSADO }

@export var golpe_onda: Golpe
@export var golpe_embestida: Golpe
@export var onda: PackedScene
@export var paseo_duracion := 0.9
## Lo que tarda en sonar la campana y lo que dura el gesto entero.
@export var suena_a := 0.68
@export var campana_duracion := 1.36
@export var aviso_embestida := 0.56
@export var embestida_velocidad := 215.0
@export var embestida_duracion := 0.95
@export var cansado_duracion := 1.0
## Si embiste contra algo duro, se queda aturdido más tiempo.
@export var aturdido_duracion := 1.9
## Cada cuántas campanadas de la segunda parte pide ayuda.
@export var campanadas_por_ayuda := 3

## El campo que protege. Lo pone la sala.
var campo: CampoRojo
var estado := Estado.PASEO
var enfadado := false

var _direccion := Vector2.DOWN
var _toca_embestir := false
var _campanadas := 0
var _ha_sonado := false
var _descanso := 0.0


func _ready() -> void:
	super()
	vida.cambiada.connect(_al_cambiar_vida)


func _pensar(_delta: float) -> void:
	match estado:
		Estado.PASEO:
			var hacia := punto_objetivo() - global_position
			if hacia.length() > 50.0:
				andar_hacia(hacia.normalized())
			else:
				encarar(hacia.normalized())
				animar("quieto")
			if _tiempo >= paseo_duracion:
				if _toca_embestir:
					_cambiar(Estado.AVISO_EMBESTIDA, "preparar")
				else:
					_ha_sonado = false
					_cambiar(Estado.CAMPANA, "campana")
				_toca_embestir = not _toca_embestir
		Estado.CAMPANA:
			if _tiempo >= suena_a and not _ha_sonado:
				_ha_sonado = true
				_tocar()
			if _tiempo >= campana_duracion:
				_cambiar(Estado.PASEO, "quieto")
		Estado.AVISO_EMBESTIDA:
			# Fija la dirección un poco antes de salir.
			if _tiempo < aviso_embestida * 0.7:
				_direccion = global_position.direction_to(punto_objetivo())
				encarar(_direccion)
			if _tiempo >= aviso_embestida:
				zona_golpe.activar(golpe_embestida)
				_cambiar(Estado.EMBESTIDA, "embestida")
		Estado.EMBESTIDA:
			velocity = _direccion * embestida_velocidad
			if _tiempo >= embestida_duracion:
				_cansarse(cansado_duracion, "freno")
		Estado.CANSADO:
			if _tiempo >= _descanso:
				_cambiar(Estado.PASEO, "quieto")


func _tras_moverse() -> void:
	if estado != Estado.EMBESTIDA:
		return
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_normal().dot(_direccion) < -0.5:
			_cansarse(aturdido_duracion, "mareo")
			return


func _cansarse(segundos: float, animacion: StringName) -> void:
	zona_golpe.desactivar()
	_descanso = segundos
	_cambiar(Estado.CANSADO, animacion)


func _tocar() -> void:
	var nueva: Onda = onda.instantiate()
	nueva.position = position
	nueva.golpe = golpe_onda
	nueva.giro = randf() * TAU
	add_sibling(nueva)
	if not enfadado:
		return
	if campo:
		campo.tirar(_campanadas % 2 == 0, 1.6)
	if _campanadas % campanadas_por_ayuda == 0:
		pide_ayuda.emit()
	_campanadas += 1


func _al_cambiar_vida(actual: int, maxima: int) -> void:
	if not enfadado and actual > 0 and actual <= maxima / 2.0:
		enfadado = true
		segunda_parte.emit()


func despertar() -> void:
	if campo:
		campo.apagar()
	super()


## Este no se marcha: se queda en la plaza.
func _irse() -> void:
	pass


func _cambiar(nuevo: Estado, animacion: StringName) -> void:
	estado = nuevo
	_tiempo = 0.0
	hacer(animacion)
