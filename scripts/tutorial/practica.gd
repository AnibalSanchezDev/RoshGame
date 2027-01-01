class_name Practica
extends "res://scripts/salas/sala_pruebas.gd"
## La sala de entrenamiento durante el tutorial. Primero enseña a moverse, pegar y
## esquivar con un bastón. Después de jurar, a usar el arma y los poderes del dios.

signal _avance

const PRIMER_SITIO := Vector2(170, 205)
const TRAS_CADA_UNA := 0.9
const AL_TERMINAR := 2.2

@onready var guia: Guia = $Guia
@onready var estafermo: Estafermo = $Estafermo

## La lección en marcha, para que solo cuente lo que toca.
var leccion := &""
var _llevas := 0
var _ha_esquivado := false
var _le_ha_dado := false


func _ready() -> void:
	super()
	$Pruebas.hide()
	guia.saltada.connect(_saltar)
	estafermo.set_physics_process(false)
	estafermo.ha_girado.connect(_al_girar)
	for muneco: Node in [$Muneco1, $Muneco2, $Muneco3]:
		muneco.get_node("Vida").golpeada.connect(func(_g: Golpe, _d: Vector2) -> void: _sumar(&"pegar"))
	jugador.ha_esquivado.connect(_al_esquivar)
	jugador.vida.golpeada.connect(_al_recibir_golpe)
	jugador.carga.usado.connect(func(indice: int) -> void: _sumar([&"poder_1", &"poder_2"][indice]))
	if Progreso.tutorial == Progreso.Tutorial.PODERES and dios_elegido:
		_ensenar_poderes()
	else:
		_ensenar_a_pelear()


func _physics_process(_delta: float) -> void:
	if leccion == &"andar" and jugador.position.distance_to(PRIMER_SITIO) < 14.0:
		_sumar(&"andar")
	elif leccion == &"energia" and jugador.carga.tiene_energia(0):
		_sumar(&"energia")


## Aquí no valen las teclas de prueba.
func _unhandled_key_input(_evento: InputEvent) -> void:
	pass


func _ensenar_a_pelear() -> void:
	jugador.dios = null
	jugador.arma = BASTON
	await _leccion(&"andar", "Muévete con {mover} hasta la señal", 1, func() -> Vector2: return PRIMER_SITIO)
	await _leccion(&"pegar", "Dale tres golpes seguidos a un muñeco con {atacar}", 3, _encima_de($Muneco1))
	await _leccion(&"esquivar", "Anda y pulsa {esquivar} para esquivar. Mientras esquivas no te pueden dar", 2)
	estafermo.set_physics_process(true)
	await _leccion(&"poste", "Acércate al poste. Cuando avise en el suelo, esquiva su golpe", 2, _encima_de(estafermo))
	estafermo.set_physics_process(false)
	await _acabar(Progreso.Tutorial.JURAR, "Ya sabes pelear. Ahora, a la taberna")


func _ensenar_poderes() -> void:
	var poderes := jugador.carga.poderes
	jugador.carga.energia = 0.0
	await _leccion(&"energia", "Ataca con {atacar}. Cada golpe que aciertas llena la barra de energía", 1, _encima_de($Muneco1))
	await _leccion(&"poder_1", "Gástala en un poder. Pulsa {poder_1} para usar %s" % poderes[0].nombre, 1)
	jugador.carga.energia = jugador.carga.energia_maxima
	await _leccion(&"poder_2", "Tienes otro. Pulsa {poder_2} para usar %s" % poderes[1].nombre, 1)
	await _acabar(Progreso.Tutorial.COMPRAR, "Cada poder tarda un poco en volver. Vamos a la taberna")


func _leccion(cual: StringName, frase: String, veces: int, donde := Callable()) -> void:
	leccion = cual
	_llevas = 0
	guia.ensenar(frase, donde)
	guia.contar(0, veces)
	while _llevas < veces:
		await _avance
		guia.contar(_llevas, veces)
	leccion = &""
	guia.felicitar()
	await get_tree().create_timer(TRAS_CADA_UNA, false).timeout


func _sumar(cual: StringName) -> void:
	if cual == leccion:
		_llevas += 1
		_avance.emit()


func _acabar(siguiente: Progreso.Tutorial, frase: String) -> void:
	Progreso.avanzar_tutorial(siguiente)
	guia.felicitar(frase)
	await get_tree().create_timer(AL_TERMINAR, false).timeout
	ir_a(otra_sala)


func _saltar() -> void:
	Progreso.avanzar_tutorial(Progreso.Tutorial.HECHO)
	ir_a(otra_sala)


func _encima_de(nodo: Node2D) -> Callable:
	return func() -> Vector2: return nodo.position + Vector2(0, -44)


func _al_esquivar() -> void:
	_ha_esquivado = true
	_sumar(&"esquivar")


func _al_recibir_golpe(_golpe: Golpe, _direccion: Vector2) -> void:
	_le_ha_dado = true
	# Aquí se viene a aprender: nadie cae.
	jugador.vida.llenar()


## Cuenta si ha esquivado cerca del poste y no le ha dado.
func _al_girar() -> void:
	if _ha_esquivado and not _le_ha_dado:
		_sumar(&"poste")
	_ha_esquivado = false
	_le_ha_dado = false
