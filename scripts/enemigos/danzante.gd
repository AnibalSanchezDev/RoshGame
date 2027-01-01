class_name Danzante
extends Enemigo
## Avisa con una reverencia y cruza la sala girando en línea recta.
## Si choca con una pared se aturde, y ahí es cuando hay que pegarle.

enum Estado { ACERCARSE, AVISO, GIRO, ATURDIDO, DESCANSO }

@export var golpe: Golpe
@export var distancia_ataque := 100.0
@export var aviso_duracion := 0.62
@export var giro_velocidad := 205.0
@export var giro_duracion := 1.3
@export var aturdido_duracion := 1.7
@export var descanso_duracion := 0.7

var estado := Estado.ACERCARSE
var _direccion := Vector2.DOWN


func _pensar(_delta: float) -> void:
	match estado:
		Estado.ACERCARSE:
			var hacia := punto_objetivo() - global_position
			if hacia.length() < distancia_ataque and _tiempo > 0.3:
				_cambiar(Estado.AVISO, "reverencia")
			else:
				andar_hacia(hacia.normalized())
		Estado.AVISO:
			# Apunta al principio y fija la dirección un poco antes de salir.
			if _tiempo < aviso_duracion * 0.65:
				_direccion = global_position.direction_to(punto_objetivo())
				encarar(_direccion)
			if _tiempo >= aviso_duracion:
				_cambiar(Estado.GIRO, "giro")
				zona_golpe.activar(golpe)
		Estado.GIRO:
			velocity = _direccion * giro_velocidad * ritmo
			if _tiempo >= giro_duracion:
				_parar(Estado.DESCANSO, "freno")
		Estado.ATURDIDO:
			if _tiempo >= aturdido_duracion:
				_cambiar(Estado.ACERCARSE, "quieto")
		Estado.DESCANSO:
			if _tiempo >= descanso_duracion:
				_cambiar(Estado.ACERCARSE, "quieto")


func _tras_moverse() -> void:
	if estado != Estado.GIRO:
		return
	for i in get_slide_collision_count():
		# Un roce de lado no lo para; un choque de frente sí.
		if get_slide_collision(i).get_normal().dot(_direccion) < -0.5:
			_parar(Estado.ATURDIDO, "mareo")
			return


func _parar(nuevo: Estado, animacion: StringName) -> void:
	zona_golpe.desactivar()
	_cambiar(nuevo, animacion)


func _cambiar(nuevo: Estado, animacion: StringName) -> void:
	estado = nuevo
	_tiempo = 0.0
	hacer(animacion)
