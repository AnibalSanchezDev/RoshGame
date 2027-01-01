class_name Sala
extends Node2D
## Lo que comparten las salas del piloto: cámara, interfaz, caída y teclas de prueba.

const DIOSES: Array[Dios] = [
	preload("res://datos/dioses/etilio.tres"),
	preload("res://datos/dioses/posfacio.tres"),
]
const BASTON: Arma = preload("res://datos/armas/baston.tres")
const APUNTADOS := ["al más cercano", "con ratón o stick", "al frente"]

## A dónde lleva la tecla 4.
@export_file("*.tscn") var otra_sala: String

@onready var fondo: Sprite2D = $Fondo
@onready var jugador: Jugador = $Jugador

## Lo elegido se mantiene al cambiar de sala.
static var _dios: Dios
static var _apuntado := Jugador.Apuntado.MAS_CERCANO

var _inicio: Vector2


func _ready() -> void:
	_inicio = jugador.position
	var medida := fondo.texture.get_size()
	jugador.camara.limit_left = 0
	jugador.camara.limit_top = 0
	jugador.camara.limit_right = int(medida.x)
	jugador.camara.limit_bottom = int(medida.y)
	if _dios:
		jugador.dios = _dios
	jugador.apuntado = _apuntado
	jugador.caido.connect(_al_caer)
	$Interfaz.seguir(jugador)
	_pintar_opciones()


## Solo para probar: 1 cambia de dios, 2 la forma de apuntar, 3 saca el bastón
## y 4 va a la otra sala.
func _unhandled_key_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if not tecla.pressed or tecla.echo:
		return
	match tecla.physical_keycode:
		KEY_1:
			jugador.dios = DIOSES[(DIOSES.find(jugador.dios) + 1) % DIOSES.size()]
			_dios = jugador.dios
		KEY_2:
			_apuntado = ((jugador.apuntado + 1) % APUNTADOS.size()) as Jugador.Apuntado
			jugador.apuntado = _apuntado
		KEY_3:
			jugador.arma = jugador.dios.arma if jugador.arma == BASTON else BASTON
		KEY_4:
			get_tree().change_scene_to_file(otra_sala)
			return
	_pintar_opciones()


func _pintar_opciones() -> void:
	$Pruebas/Opciones/Dios.text = "1 %s: %s" % [jugador.dios.nombre, jugador.arma.nombre]
	$Pruebas/Opciones/Apuntado.text = "2 Apunta " + APUNTADOS[jugador.apuntado]


func _al_caer() -> void:
	await get_tree().create_timer(1.0).timeout
	_volver_a_empezar()


func _volver_a_empezar() -> void:
	jugador.revivir(_inicio)
