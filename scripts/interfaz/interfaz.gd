class_name Interfaz
extends CanvasLayer
## Vida, energía y poderes del jugador.

const ANCHO_ENERGIA := 53.0

@onready var gotas: HBoxContainer = $Vida
@onready var energia: ColorRect = $Energia/Lleno
@onready var iconos: Array[IconoPoder] = [$Poder1, $Poder2]

var monedas := 0:
	set(valor):
		monedas = valor
		$Monedas/Cuantas.text = str(valor)

var _jugador: Jugador


func seguir(jugador: Jugador) -> void:
	_jugador = jugador
	jugador.vida.cambiada.connect(_pintar_vida)
	_pintar_vida(jugador.vida.actual, jugador.vida.maxima)
	for icono in iconos:
		icono.carga = jugador.carga
	jugador.carga.poderes_cambiados.connect(_pintar_dones)
	_pintar_dones()
	jugador.carga.fallido.connect(func(indice: int) -> void: iconos[indice].avisar())


func _process(_delta: float) -> void:
	if _jugador:
		var carga := _jugador.carga
		energia.size.x = roundf(ANCHO_ENERGIA * carga.energia / carga.energia_maxima)


## Sin dios no hay energía ni poderes que enseñar.
func _pintar_dones() -> void:
	var tiene := not _jugador.carga.poderes.is_empty()
	for nodo: CanvasItem in [$Energia, $Poder1, $Poder2, $Tecla1, $Tecla2]:
		nodo.visible = tiene


func _pintar_vida(actual: int, maxima: int) -> void:
	while gotas.get_child_count() < maxima:
		var otra: TextureRect = gotas.get_child(0).duplicate()
		otra.texture = otra.texture.duplicate()
		gotas.add_child(otra)
	for i in gotas.get_child_count():
		var textura: AtlasTexture = gotas.get_child(i).texture
		textura.region.position.x = 0.0 if i < actual else 9.0
