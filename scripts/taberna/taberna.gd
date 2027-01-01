class_name Taberna
extends Sala
## El centro del juego: aquí se jura a un dios, se compran mejoras y se sale.

const AL_ENTRAR := "Habla con un dios y júrale para poder salir"
const SIN_DIOS := "Antes de salir, jura a uno de los dioses"

@export_file("*.tscn") var calles: String

@onready var panel: PanelOpciones = $PanelOpciones
@onready var dicho: Label = $Pruebas/Dicho
@onready var tabernera: Parroquiano = $Tabernera
@onready var clientes: Array[Parroquiano] = [$Etilio, $Posfacio]

var _tween_dicho: Tween


func _ready() -> void:
	# Se elige dios antes de cada partida.
	dios_elegido = null
	super()
	jugador.dios = null
	jugador.desarmado = true
	limitar_camara(($Fondo as Sprite2D).texture.get_size())
	$Interfaz.monedas = Progreso.monedas
	for cliente in clientes:
		cliente.atencion.acercado.connect(decir.bind(cliente.frase))
		cliente.atencion.usada.connect(_hablar_con.bind(cliente))
	tabernera.atencion.acercado.connect(decir.bind(tabernera.frase))
	tabernera.atencion.usada.connect(_comprar)
	$Salida.usada.connect(_salir_a_las_calles)
	$Entrenamiento.usada.connect(ir_a.bind(otra_sala))
	decir(AL_ENTRAR)


func _hablar_con(cliente: Parroquiano) -> void:
	_callar()
	var dios := cliente.dios
	var tarjetas: Array[Dictionary] = [{
		icono = dios.arma.icono, encima = "Arma", nombre = dios.arma.nombre,
		texto = dios.arma.descripcion, debajo = ""}]
	for poder in dios.poderes:
		tarjetas.append({icono = poder.icono, encima = "Poder", nombre = poder.nombre,
			texto = poder.descripcion, debajo = "%d energía" % poder.coste})
	var elegida := await panel.ofrecer(dios.nombre, dios.lema, tarjetas, "J Jurar    Espacio Salir", true)
	jugador.olvidar_botones()
	if elegida < 0:
		return
	dios_elegido = dios
	jugador.dios = dios
	cliente.hacer(&"elegido")
	for otro in clientes:
		otro.jurado = otro == cliente
	_pintar_opciones()
	decir("Has jurado a %s. Ya puedes salir." % dios.nombre)


func _comprar() -> void:
	_callar()
	var marcada := 0
	while true:
		var tarjetas: Array[Dictionary] = []
		for mejora in Progreso.MEJORAS:
			var lleno := Progreso.al_maximo(mejora)
			tarjetas.append({icono = mejora.icono,
				encima = "%d de %d" % [Progreso.nivel(mejora), mejora.precios.size()],
				nombre = mejora.nombre, texto = mejora.descripcion,
				debajo = "Al máximo" if lleno else "%d monedas" % Progreso.precio(mejora)})
		marcada = await panel.ofrecer("La tabernera", "Tienes %d monedas" % Progreso.monedas,
			tarjetas, "J Comprar    Espacio Salir", false, maxi(marcada, 0))
		jugador.olvidar_botones()
		if marcada < 0:
			return
		var mejora := Progreso.MEJORAS[marcada]
		if Progreso.comprar(mejora):
			# Vuelve a contar desde lo normal del jugador, con lo recién comprado.
			jugador.velocidad = _velocidad_normal
			Progreso.aplicar(jugador)
			$Interfaz.monedas = Progreso.monedas
			tabernera.hacer(&"vender")
		elif not Progreso.al_maximo(mejora):
			decir("No te llega. Vuelve con más monedas.")
			return


func _salir_a_las_calles() -> void:
	if dios_elegido:
		ir_a(calles)
	else:
		decir(SIN_DIOS)


func decir(texto: String) -> void:
	_callar()
	dicho.text = texto
	dicho.modulate.a = 1.0
	_tween_dicho = create_tween()
	_tween_dicho.tween_interval(3.0)
	_tween_dicho.tween_property(dicho, "modulate:a", 0.0, 0.4)


func _callar() -> void:
	if _tween_dicho:
		_tween_dicho.kill()
	dicho.modulate.a = 0.0
