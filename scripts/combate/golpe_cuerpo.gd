class_name GolpeCuerpo
extends Node2D
## Un golpe de cerca: el dibujo del arma y la zona que golpea.

signal acertado(zona: ZonaDano)

@onready var efecto: AnimatedSprite2D = $Efecto
@onready var zona_golpe: ZonaGolpe = $ZonaGolpe
@onready var forma: CircleShape2D = $ZonaGolpe/Forma.shape

var _ataque: Ataque


func _ready() -> void:
	efecto.hide()
	zona_golpe.acertado.connect(acertado.emit)


func empezar(ataque: Ataque, direccion: Vector2) -> void:
	_ataque = ataque
	zona_golpe.desactivar()
	zona_golpe.position = direccion * ataque.alcance
	forma.radius = ataque.radio
	# Hay un dibujo recto y otro en diagonal; los demás salen girando 90 grados,
	# que no deforma los píxeles.
	var octavo := 0 if ataque.giro else posmod(roundi(direccion.angle() / (PI / 4.0)), 8)
	var diagonal := octavo % 2
	efecto.animation = ataque.animacion if ataque.giro else StringName(
		"%s_%s" % [ataque.animacion, "diagonal" if diagonal else "recto"])
	efecto.rotation = (octavo - diagonal) * PI / 4.0
	efecto.z_index = -1 if direccion.y < -0.5 else 0
	efecto.frame = 0
	efecto.show()


## Se llama en cada fotograma con el tiempo desde que empezó.
func avanzar(tiempo: float) -> void:
	var total := efecto.sprite_frames.get_frame_count(efecto.animation)
	var fin_activo := _ataque.preparacion + _ataque.activo
	if tiempo < _ataque.preparacion:
		efecto.frame = 0
	elif tiempo < fin_activo:
		if zona_golpe.esta_libre():
			zona_golpe.activar(_ataque.golpe)
		efecto.frame = 1 + int((tiempo - _ataque.preparacion) / _ataque.activo * (total - 3))
	else:
		zona_golpe.desactivar()
		var parte := (tiempo - fin_activo) / _ataque.recuperacion
		efecto.frame = mini(total - 2 + int(parte * 2.0), total - 1)


func terminar() -> void:
	zona_golpe.desactivar()
	efecto.hide()
