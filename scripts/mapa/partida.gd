class_name Partida
extends Sala
## Una partida por las calles del pueblo: monta el mapa y pasa de una calle a otra.

signal calle_cambiada(calle: Calle)

const FUNDIDO := 0.16
## Lo que se deja hablar al pregonero antes de acabar.
const TRAS_EL_JEFE := 6.0
## Lo que se explica en la primera partida, al llegar a cada tipo de calle.
const CONSEJOS := {
	Mapa.Tipo.INICIO: "Busca una salida. En el mapa, lo turquesa es una mejora",
	Mapa.Tipo.CALLE: "Despierta a todos los vecinos para abrir las salidas",
	Mapa.Tipo.EVENTO: "Acércate para mejorar uno de tus poderes",
	Mapa.Tipo.JEFE: "Despierta al pregonero y no toques su campo rojo",
}
const CONSEJO_DURA := 4.5
## Vida que se recupera al dejar una calle tranquila.
const CURA := 1

@export var zona: Zona
## Con 0, un mapa distinto cada vez. Con otro número, siempre el mismo.
@export var semilla := 0

@onready var minimapa: Minimapa = $Pruebas/Minimapa
@onready var barra_jefe: BarraJefe = $Pruebas/BarraJefe
@onready var aviso: Label = $Pruebas/Aviso
@onready var panel: PanelOpciones = $PanelOpciones
@onready var resumen: Resumen = $Resumen
@onready var telon: ColorRect = $Telon/Color

var mapa: Mapa
var calle: Calle
var cambiando := false
## Las ganadas en esta partida.
var monedas := 0:
	set(valor):
		monedas = valor
		$Interfaz.monedas = valor

var _fijos: Array[Node] = []
var _explicado := {}
var _tween_aviso: Tween


func _ready() -> void:
	super()
	_fijos = get_children()
	nueva()


## Al irse se deja de creer: antes de cada partida se vuelve a jurar.
func _exit_tree() -> void:
	dios_elegido = null


## Además de las teclas comunes, 5 lleva a la puerta del jefe y 6 a un mapa nuevo.
func _unhandled_key_input(evento: InputEvent) -> void:
	super(evento)
	var tecla := evento as InputEventKey
	if not tecla.pressed or tecla.echo or cambiando:
		return
	match tecla.physical_keycode:
		KEY_5:
			_cambiar(mapa.jefe, mapa.jefe.puertas[0])
		KEY_6:
			jugador.revivir(_inicio)
			nueva()


func nueva() -> void:
	jugador.recibir_dones()
	monedas = 0
	mapa = Mapa.generar(zona, semilla if semilla else randi())
	minimapa.mapa = mapa
	_entrar(mapa.casillas[Vector2i.ZERO], Vector2i.ZERO)
	if Progreso.partidas > 0:
		avisar(zona.nombre)


## Pone la calle de esa casilla, con el jugador en la puerta por la que llega.
func _entrar(casilla: Mapa.Casilla, por: Vector2i) -> void:
	if is_instance_valid(calle):
		calle.recoger_monedas()
	for hijo in get_children():
		if not hijo in _fijos:
			# Fuera ya, para que la calle nueva no se mezcle con la vieja.
			remove_child(hijo)
			hijo.queue_free()
	barra_jefe.hide()
	jugador.corriente = Vector2.ZERO
	jugador.interactuar = Callable()
	calle = casilla.escena.instantiate()
	var puerta: Puerta = null
	for hija: Puerta in calle.find_children("*", "Puerta"):
		if hija.direccion() == por:
			puerta = hija
	jugador.position = puerta.entrada() if puerta else (calle.get_node("Inicio") as Marker2D).position
	calle.preparar(casilla, jugador)
	calle.salida.connect(_al_salir)
	calle.limpiada.connect(_al_limpiar)
	calle.aviso.connect(avisar)
	calle.jefe_presentado.connect(_presentar_jefe)
	calle.moneda_cogida.connect(func() -> void: monedas += 1)
	calle.oferta_abierta.connect(_abrir_oferta)
	add_child(calle)
	casilla.visitada = true
	limitar_camara(calle.fondo.texture.get_size())
	jugador.camara.reset_physics_interpolation()
	minimapa.actual = casilla
	_aconsejar(casilla.tipo)
	calle_cambiada.emit(calle)


func _aconsejar(tipo: Mapa.Tipo) -> void:
	if Progreso.partidas == 0 and not tipo in _explicado:
		_explicado[tipo] = true
		avisar(CONSEJOS[tipo], CONSEJO_DURA)


func _al_salir(puerta: Puerta) -> void:
	if cambiando or jugador.estado == Jugador.Estado.CAIDO:
		return
	var siguiente := mapa.vecina(calle.casilla, puerta.direccion())
	_cambiar(siguiente, -puerta.direccion())


func _cambiar(casilla: Mapa.Casilla, por: Vector2i) -> void:
	cambiando = true
	jugador.process_mode = Node.PROCESS_MODE_DISABLED
	var fundido := create_tween()
	fundido.tween_property(telon, "modulate:a", 1.0, FUNDIDO)
	await fundido.finished
	_entrar(casilla, por)
	jugador.process_mode = Node.PROCESS_MODE_INHERIT
	fundido = create_tween()
	fundido.tween_property(telon, "modulate:a", 0.0, FUNDIDO)
	cambiando = false


func _al_limpiar() -> void:
	jugador.vida.curar(CURA)
	minimapa.queue_redraw()
	if calle.casilla == mapa.jefe:
		barra_jefe.hide()
		var jugada := mapa
		await get_tree().create_timer(TRAS_EL_JEFE, false).timeout
		if jugada == mapa and jugador.estado != Jugador.Estado.CAIDO:
			_terminar(true)


func _presentar_jefe(jefe: Pregonero) -> void:
	barra_jefe.seguir(jefe.vida)
	if Progreso.partidas > 0:
		avisar("¡Oíd, oíd!")


func _abrir_oferta(evento: Evento) -> void:
	var casilla := calle.casilla
	if casilla.oferta.is_empty():
		casilla.oferta.assign(mapa.sortear(jugador.mejoras_posibles(), evento.opciones))
	if casilla.oferta.is_empty():
		avisar("Tus poderes ya están mejorados")
		return
	if jugador.vida.actual <= evento.coste_vida:
		avisar("No te queda vida para pagar")
		return
	var tarjetas: Array[Dictionary] = []
	for mejora in casilla.oferta:
		tarjetas.append({icono = mejora.icono, encima = mejora.poder.nombre, nombre = mejora.nombre,
			texto = mejora.descripcion, debajo = mejora.estilo})
	var indice := await panel.ofrecer(evento.nombre, evento.texto, tarjetas)
	jugador.olvidar_botones()
	if indice < 0:
		return
	var elegida := casilla.oferta[indice]
	if evento.coste_vida > 0:
		jugador.vida.pagar(evento.coste_vida)
	jugador.mejorar(elegida)
	evento.terminar()
	minimapa.queue_redraw()
	avisar("%s: %s" % [elegida.poder.nombre, elegida.nombre], 2.5)


func _al_caer() -> void:
	await get_tree().create_timer(1.2, false).timeout
	_terminar(false)


## Cobra antes de enseñar el resumen, por si se cierra el juego ahí.
func _terminar(victoria: bool) -> void:
	calle.recoger_monedas()
	await resumen.ensenar(victoria, monedas, Progreso.cobrar(monedas, victoria))
	ir_a(otra_sala)


func avisar(texto: String, segundos := 1.6) -> void:
	aviso.text = texto
	aviso.modulate.a = 1.0
	if _tween_aviso:
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(segundos)
	_tween_aviso.tween_property(aviso, "modulate:a", 0.0, 0.4)
