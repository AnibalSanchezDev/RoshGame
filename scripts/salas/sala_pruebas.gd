extends Node2D
## Sala para probar el movimiento y el combate.

const ARMAS: Array[Arma] = [
	preload("res://datos/armas/jarra.tres"),
	preload("res://datos/armas/baston.tres"),
]
const APUNTADOS := ["al más cercano", "con ratón o stick", "al frente"]

@onready var fondo: Sprite2D = $Fondo
@onready var jugador: Jugador = $Jugador
@onready var gotas: HBoxContainer = $Interfaz/Vida

var _inicio: Vector2


func _ready() -> void:
	_inicio = jugador.position
	var medida := fondo.texture.get_size()
	jugador.camara.limit_left = 0
	jugador.camara.limit_top = 0
	jugador.camara.limit_right = int(medida.x)
	jugador.camara.limit_bottom = int(medida.y)
	jugador.vida.cambiada.connect(_pintar_vida)
	jugador.caido.connect(_al_caer)
	# Cada ayuda desaparece cuando ya se ha usado.
	jugador.ha_atacado.connect($Interfaz/Ayuda/Atacar.hide)
	jugador.ha_esquivado.connect($Interfaz/Ayuda/Esquivar.hide)
	_pintar_vida(jugador.vida.actual, jugador.vida.maxima)
	_pintar_opciones()


## Solo en esta sala: 1 cambia de arma y 2 cambia la forma de apuntar.
func _unhandled_key_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if not tecla.pressed or tecla.echo:
		return
	match tecla.physical_keycode:
		KEY_1:
			jugador.arma = ARMAS[(ARMAS.find(jugador.arma) + 1) % ARMAS.size()]
		KEY_2:
			jugador.apuntado = ((jugador.apuntado + 1) % APUNTADOS.size()) as Jugador.Apuntado
	_pintar_opciones()


func _pintar_opciones() -> void:
	$Interfaz/Opciones/Arma.text = "1 Arma: " + jugador.arma.nombre
	$Interfaz/Opciones/Apuntado.text = "2 Apunta " + APUNTADOS[jugador.apuntado]
	$Interfaz/Opciones/Apuntado.visible = jugador.arma.ataques[0].proyectil != null


func _process(_delta: float) -> void:
	if jugador.position.distance_to(_inicio) > 30.0:
		$Interfaz/Ayuda/Mover.hide()


func _pintar_vida(actual: int, _maxima: int) -> void:
	for i in gotas.get_child_count():
		var textura: AtlasTexture = gotas.get_child(i).texture
		textura.region.position.x = 0.0 if i < actual else 9.0


func _al_caer() -> void:
	await get_tree().create_timer(1.0).timeout
	jugador.revivir(_inicio)
