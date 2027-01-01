class_name Sala
extends Node2D
## Lo que comparten las salas del juego: cámara, interfaz, caída y teclas de prueba.

const DIOSES: Array[Dios] = [
	preload("res://datos/dioses/etilio.tres"),
	preload("res://datos/dioses/posfacio.tres"),
]
const BASTON: Arma = preload("res://datos/armas/baston.tres")
const APUNTADOS := ["al más cercano", "con ratón o stick", "al frente"]

## A dónde lleva la tecla 4.
@export_file("*.tscn") var otra_sala: String

@onready var jugador: Jugador = $Jugador

## Lo elegido se mantiene al cambiar de sala.
static var dios_elegido: Dios
static var _apuntado := Jugador.Apuntado.MAS_CERCANO

var _inicio: Vector2
var _velocidad_normal := 0.0


func _ready() -> void:
	_inicio = jugador.position
	_velocidad_normal = jugador.velocidad
	if dios_elegido:
		jugador.dios = dios_elegido
	jugador.apuntado = _apuntado
	Progreso.aplicar(jugador)
	jugador.caido.connect(_al_caer)
	$Interfaz.seguir(jugador)
	_pintar_opciones()


func limitar_camara(medida: Vector2) -> void:
	jugador.camara.limit_left = 0
	jugador.camara.limit_top = 0
	jugador.camara.limit_right = int(medida.x)
	jugador.camara.limit_bottom = int(medida.y)


func ir_a(escena: String) -> void:
	# Al final del paso, para no quitar la sala mientras el jugador se mueve.
	get_tree().change_scene_to_file.call_deferred(escena)


## Solo para probar: 1 cambia de dios, 2 la forma de apuntar, 3 saca el bastón
## y 4 va a la otra sala.
func _unhandled_key_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if not tecla.pressed or tecla.echo:
		return
	match tecla.physical_keycode:
		KEY_1:
			if not jugador.desarmado:
				dios_elegido = DIOSES[(DIOSES.find(jugador.dios) + 1) % DIOSES.size()]
				jugador.dios = dios_elegido
		KEY_2:
			_apuntado = ((jugador.apuntado + 1) % APUNTADOS.size()) as Jugador.Apuntado
			jugador.apuntado = _apuntado
		KEY_3:
			if not jugador.desarmado:
				jugador.arma = jugador.dios.arma if jugador.arma == BASTON else BASTON
		KEY_4:
			ir_a(otra_sala)
			return
	_pintar_opciones()


func _pintar_opciones() -> void:
	if jugador.dios:
		$Pruebas/Opciones/Dios.text = "1 %s: %s" % [jugador.dios.nombre, jugador.arma.nombre]
	$Pruebas/Opciones/Apuntado.text = "2 Apunta " + APUNTADOS[jugador.apuntado]


func _al_caer() -> void:
	await get_tree().create_timer(1.0).timeout
	jugador.revivir(_inicio)
