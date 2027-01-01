extends Node2D
## Sala para probar el movimiento, el combate y los poderes.

const DIOSES: Array[Dios] = [
	preload("res://datos/dioses/etilio.tres"),
	preload("res://datos/dioses/posfacio.tres"),
]
const BASTON: Arma = preload("res://datos/armas/baston.tres")
const APUNTADOS := ["al más cercano", "con ratón o stick", "al frente"]

@onready var fondo: Sprite2D = $Fondo
@onready var jugador: Jugador = $Jugador

var _inicio: Vector2


func _ready() -> void:
	_inicio = jugador.position
	var medida := fondo.texture.get_size()
	jugador.camara.limit_left = 0
	jugador.camara.limit_top = 0
	jugador.camara.limit_right = int(medida.x)
	jugador.camara.limit_bottom = int(medida.y)
	jugador.caido.connect(_al_caer)
	$Interfaz.seguir(jugador)
	# Cada ayuda desaparece cuando ya se ha usado.
	jugador.ha_atacado.connect($Pruebas/Ayuda/Atacar.hide)
	jugador.ha_esquivado.connect($Pruebas/Ayuda/Esquivar.hide)
	jugador.carga.usado.connect(func(_indice: int) -> void: $Pruebas/Ayuda/Poderes.hide())
	_pintar_opciones()


## Solo en esta sala: 1 cambia de dios, 2 la forma de apuntar y 3 saca el bastón.
func _unhandled_key_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if not tecla.pressed or tecla.echo:
		return
	match tecla.physical_keycode:
		KEY_1:
			jugador.dios = DIOSES[(DIOSES.find(jugador.dios) + 1) % DIOSES.size()]
		KEY_2:
			jugador.apuntado = ((jugador.apuntado + 1) % APUNTADOS.size()) as Jugador.Apuntado
		KEY_3:
			jugador.arma = jugador.dios.arma if jugador.arma == BASTON else BASTON
	_pintar_opciones()


func _pintar_opciones() -> void:
	$Pruebas/Opciones/Dios.text = "1 %s: %s" % [jugador.dios.nombre, jugador.arma.nombre]
	$Pruebas/Opciones/Apuntado.text = "2 Apunta " + APUNTADOS[jugador.apuntado]


func _al_caer() -> void:
	await get_tree().create_timer(1.0).timeout
	jugador.revivir(_inicio)
