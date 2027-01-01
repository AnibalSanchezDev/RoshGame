class_name Calle
extends Node2D
## Una sala del mapa. Para diseñar otra, duplica una escena de escenas/calles/ y
## mueve los muebles, las puertas y los puntos donde salen los enemigos.

## Todos los enemigos han despertado.
signal limpiada
signal salida(puerta: Puerta)
signal aviso(texto: String, segundos: float)
signal jefe_presentado(jefe: Pregonero)
signal moneda_cogida
signal oferta_abierta(evento: Evento)

const ENTRE_TANDAS := 1.0
const MONEDA := preload("res://escenas/taberna/moneda.tscn")

@onready var fondo: Sprite2D = $Fondo

var casilla: Mapa.Casilla
var jugador: Jugador
var puertas: Array[Puerta] = []
var _tandas: Array[Array] = []


func preparar(nueva: Mapa.Casilla, quien: Jugador) -> void:
	casilla = nueva
	jugador = quien


func _ready() -> void:
	puertas.assign(find_children("*", "Puerta"))
	for puerta in puertas:
		puerta.cruzada.connect(salida.emit)
	if casilla.tipo == Mapa.Tipo.EVENTO:
		_poner_evento()
	if casilla.limpia or casilla.tipo in [Mapa.Tipo.INICIO, Mapa.Tipo.EVENTO]:
		casilla.limpia = true
		_poner_puertas(Puerta.Estado.ABIERTA)
	else:
		_empezar()


func puerta_hacia(direccion: Vector2i) -> Puerta:
	for puerta in puertas:
		if puerta.direccion() == direccion:
			return puerta
	return null


func enemigos() -> Array[Enemigo]:
	var quedan: Array[Enemigo] = []
	for hijo in get_children():
		if hijo is Enemigo and not hijo.despierto:
			quedan.append(hijo)
	return quedan


func sacar(escena: PackedScene, sitio: Vector2) -> Enemigo:
	var nuevo: Enemigo = escena.instantiate()
	nuevo.position = sitio
	nuevo.despertado.connect(_soltar_monedas)
	nuevo.despertado.connect(_al_despertar)
	add_child(nuevo)
	return nuevo


func _empezar() -> void:
	pelear(casilla.encuentro)


## Cierra las salidas y saca a los enemigos.
func pelear(encuentro: Encuentro) -> void:
	casilla.limpia = false
	_poner_puertas(Puerta.Estado.CERRADA)
	_tandas = encuentro.tandas()
	_siguiente_tanda()


func _poner_evento() -> void:
	var evento: Evento = casilla.evento.instantiate()
	evento.position = ($Evento as Marker2D).position
	evento.calle = self
	add_child(evento)


func _siguiente_tanda() -> void:
	var tanda: Array = _tandas.pop_front()
	var sitios := _sitios_lejanos()
	for i in tanda.size():
		sacar(tanda[i], sitios[i % sitios.size()])


func _sitios_lejanos() -> Array[Vector2]:
	var sitios: Array[Vector2] = []
	for punto: Marker2D in $Enemigos.get_children():
		sitios.append(punto.position)
	sitios.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.distance_to(jugador.position) > b.distance_to(jugador.position))
	return sitios


func _al_despertar(_quien: Enemigo) -> void:
	if not enemigos().is_empty():
		return
	if _tandas.is_empty():
		_terminar()
		return
	await get_tree().create_timer(ENTRE_TANDAS, false, true).timeout
	if is_inside_tree():
		_siguiente_tanda()


func _terminar() -> void:
	casilla.limpia = true
	quitar_ataques()
	_poner_puertas(Puerta.Estado.ABIERTA)
	limpiada.emit()


func _soltar_monedas(quien: Enemigo) -> void:
	for i in quien.monedas:
		var moneda: Moneda = MONEDA.instantiate()
		moneda.position = quien.position
		moneda.jugador = jugador
		moneda.cogida.connect(moneda_cogida.emit)
		add_child.call_deferred(moneda)


## Al irse, las que aún estaban en el aire también cuentan.
func recoger_monedas() -> void:
	for hijo in get_children():
		if hijo is Moneda and not hijo.is_queued_for_deletion():
			moneda_cogida.emit()
			hijo.free()


func quitar_ataques() -> void:
	for hijo in get_children():
		if hijo is Onda or hijo is Farolillo:
			hijo.queue_free()


func _poner_puertas(estado: Puerta.Estado) -> void:
	for puerta in puertas:
		puerta.poner(estado if puerta.direccion() in casilla.puertas else Puerta.Estado.TAPIADA)
