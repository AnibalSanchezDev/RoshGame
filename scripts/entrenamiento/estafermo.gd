class_name Estafermo
extends StaticBody2D
## Poste giratorio para practicar la esquiva: avisa en el suelo y luego golpea.
## Mareado, gira sin parar y les da a los muñecos en vez de al jugador.

signal ha_girado

@export var golpe: Golpe
## Solo se pone en marcha si el jugador está a esta distancia.
@export var distancia := 85.0
@export var descanso := 1.3
@export var aviso_duracion := 0.9
@export var giro_duracion := 0.3

@onready var vida: Vida = $Vida
@onready var sprite: Sprite2D = $Sprite
@onready var aviso: Sprite2D = $Aviso
@onready var mareo: Mareo = $Mareo
@onready var zona_golpe: ZonaGolpe = $ZonaGolpe

enum Estado { DESCANSO, AVISO, GIRO }

var estado := Estado.DESCANSO
var _tiempo := 0.0


func _ready() -> void:
	aviso.hide()
	vida.golpeada.connect(_al_recibir_golpe)


func _physics_process(delta: float) -> void:
	_tiempo += delta
	if estado != Estado.GIRO:
		zona_golpe.capas = ZonaGolpe.CAPA_ENEMIGOS if mareo.activo else ZonaGolpe.CAPA_JUGADOR
	match estado:
		Estado.DESCANSO:
			if mareo.activo and _tiempo >= 0.25 or _tiempo >= descanso and _jugador_cerca():
				_cambiar(Estado.AVISO)
				aviso.show()
		Estado.AVISO:
			aviso.frame = mini(int(_tiempo / aviso_duracion * 5.0), 4)
			if _tiempo >= aviso_duracion:
				_cambiar(Estado.GIRO)
				aviso.hide()
				zona_golpe.activar(golpe)
		Estado.GIRO:
			sprite.frame = int(_tiempo / giro_duracion * 16.0) % 8
			if _tiempo >= giro_duracion:
				_cambiar(Estado.DESCANSO)
				sprite.frame = 0
				zona_golpe.desactivar()
				ha_girado.emit()


func _cambiar(nuevo: Estado) -> void:
	estado = nuevo
	_tiempo = 0.0


func _jugador_cerca() -> bool:
	var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
	return jugador != null and jugador.global_position.distance_to(global_position) < distancia


func _al_recibir_golpe(golpe_recibido: Golpe, _direccion: Vector2) -> void:
	if golpe_recibido.dano == 0:
		return
	var material_sprite: ShaderMaterial = sprite.material
	material_sprite.set_shader_parameter("cantidad", 1.0)
	await get_tree().create_timer(0.07).timeout
	material_sprite.set_shader_parameter("cantidad", 0.0)
