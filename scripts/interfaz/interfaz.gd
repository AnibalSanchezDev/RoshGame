class_name Interfaz
extends CanvasLayer
## Vida, energía y poderes del jugador.

const ANCHO_ENERGIA := 53.0

@onready var gotas: HBoxContainer = $Vida
@onready var energia: ColorRect = $Energia/Lleno
@onready var iconos: Array[IconoPoder] = [$Poder1, $Poder2]

var _jugador: Jugador


func seguir(jugador: Jugador) -> void:
	_jugador = jugador
	jugador.vida.cambiada.connect(_pintar_vida)
	_pintar_vida(jugador.vida.actual, jugador.vida.maxima)
	for icono in iconos:
		icono.carga = jugador.carga
	jugador.carga.fallido.connect(func(indice: int) -> void: iconos[indice].avisar())


func _process(_delta: float) -> void:
	if _jugador:
		var carga := _jugador.carga
		energia.size.x = roundf(ANCHO_ENERGIA * carga.energia / carga.energia_maxima)


func _pintar_vida(actual: int, _maxima: int) -> void:
	for i in gotas.get_child_count():
		var textura: AtlasTexture = gotas.get_child(i).texture
		textura.region.position.x = 0.0 if i < actual else 9.0
