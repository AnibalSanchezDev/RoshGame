class_name Plaza
extends Sala
## La plaza del pueblo: tres rondas de vecinos sin memoria y, al final, el pregonero.

signal ronda_empezada(numero: int)
signal terminada

const DANZANTE := preload("res://escenas/enemigos/danzante.tscn")
const FAROLERO := preload("res://escenas/enemigos/farolero.tscn")
const TAMBORILERA := preload("res://escenas/enemigos/tamborilera.tscn")
const PREGONERO := preload("res://escenas/enemigos/pregonero.tscn")
## Quién sale en cada ronda. La última es la del jefe.
const RONDAS: Array[Array] = [
	[DANZANTE, DANZANTE],
	[DANZANTE, FAROLERO, TAMBORILERA],
	[DANZANTE, DANZANTE, FAROLERO, FAROLERO, TAMBORILERA],
	[PREGONERO],
]
const SITIOS: Array[Vector2] = [
	Vector2(100, 120), Vector2(380, 120), Vector2(240, 104), Vector2(70, 220), Vector2(410, 220),
]
const DANZANTES_DEL_JEFE := 2
const ENTRE_RONDAS := 1.8

@onready var campo: CampoRojo = $CampoRojo
@onready var barra_jefe: BarraJefe = $Pruebas/BarraJefe
@onready var aviso: Label = $Pruebas/Aviso

var ronda := -1
var jefe: Pregonero
## Cambia al empezar o repetir una ronda, para olvidar lo que quedara pendiente.
var _vuelta := 0
var _tween_aviso: Tween


func _ready() -> void:
	super()
	_empezar(0)


## Además de las teclas comunes, 5 salta a la ronda siguiente.
func _unhandled_key_input(evento: InputEvent) -> void:
	super(evento)
	var tecla := evento as InputEventKey
	if tecla.pressed and not tecla.echo and tecla.physical_keycode == KEY_5:
		_empezar((ronda + 1) % RONDAS.size())


func enemigos() -> Array[Enemigo]:
	var vivos: Array[Enemigo] = []
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		if not nodo.is_queued_for_deletion() and not nodo.despierto:
			vivos.append(nodo)
	return vivos


func _empezar(numero: int) -> void:
	_vuelta += 1
	var vuelta := _vuelta
	ronda = numero
	_limpiar()
	_avisar("¡Oíd, oíd!" if numero == RONDAS.size() - 1 else "Ronda %d de %d" % [numero + 1, RONDAS.size()])
	await get_tree().create_timer(1.0, false, true).timeout
	if vuelta != _vuelta:
		return
	for i in RONDAS[numero].size():
		var nuevo := _sacar(RONDAS[numero][i], SITIOS[i])
		if nuevo is Pregonero:
			_presentar_jefe(nuevo)
	ronda_empezada.emit(numero)


func _sacar(escena: PackedScene, sitio: Vector2) -> Enemigo:
	var nuevo: Enemigo = escena.instantiate()
	nuevo.position = sitio
	nuevo.despertado.connect(_al_despertar)
	add_child(nuevo)
	return nuevo


func _presentar_jefe(nuevo: Pregonero) -> void:
	jefe = nuevo
	jefe.campo = campo
	jefe.pide_ayuda.connect(_mandar_ayuda)
	jefe.segunda_parte.connect(_avisar.bind("¡El campo despierta!"))
	barra_jefe.seguir(jefe.vida)


func _mandar_ayuda() -> void:
	# Salen por los lados más lejanos al jugador.
	var sitios := SITIOS.duplicate()
	sitios.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.distance_to(jugador.position) > b.distance_to(jugador.position))
	for i in maxi(DANZANTES_DEL_JEFE - (enemigos().size() - 1), 0):
		_sacar(DANZANTE, sitios[i])


func _al_despertar(quien: Enemigo) -> void:
	if quien is Pregonero:
		_ganar()
	elif jefe == null and enemigos().is_empty():
		var vuelta := _vuelta
		await get_tree().create_timer(ENTRE_RONDAS, false, true).timeout
		if vuelta == _vuelta:
			_empezar(ronda + 1)


func _ganar() -> void:
	for otro in enemigos():
		otro.despertar()
	_quitar_ataques()
	barra_jefe.hide()
	_avisar("«¡Espera! ¡Yo sé cómo te llamas!»", 5.0)
	terminada.emit()


func _volver_a_empezar() -> void:
	super()
	# Si cayó a la vez que el jefe, la victoria vale.
	if not (jefe and is_instance_valid(jefe) and jefe.despierto):
		_empezar(ronda)


func _limpiar() -> void:
	for nodo in get_tree().get_nodes_in_group("enemigos"):
		nodo.queue_free()
	_quitar_ataques()
	jefe = null
	campo.encender()
	barra_jefe.hide()


func _quitar_ataques() -> void:
	for nodo in get_children():
		if nodo is Onda or nodo is Farolillo:
			nodo.queue_free()


func _avisar(texto: String, segundos := 1.6) -> void:
	aviso.text = texto
	aviso.modulate.a = 1.0
	if _tween_aviso:
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(segundos)
	_tween_aviso.tween_property(aviso, "modulate:a", 0.0, 0.4)
