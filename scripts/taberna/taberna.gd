class_name Taberna
extends Sala
## El centro del juego: aquí se jura a un dios, se compran mejoras y se sale.

const AL_ENTRAR := "Habla con un dios y júrale para poder salir"
const GUIA := {
	Progreso.Tutorial.JURAR: "Acércate a un dios y habla con {atacar}. Júrale al que más te guste",
	Progreso.Tutorial.PODERES: "Prueba lo que te ha dado. Entra por la puerta de la izquierda",
	Progreso.Tutorial.COMPRAR: "La tabernera te regala unas monedas. Cómprale algo en la barra",
	Progreso.Tutorial.SALIR: "Ya estás listo. Sal a las calles por la puerta de la derecha",
}
const SIN_DIOS := "Antes de salir, jura a uno de los dioses"

@export_file("*.tscn") var calles: String
@export_file("*.tscn") var practica: String

@onready var panel: PanelOpciones = $PanelOpciones
@onready var dicho: Label = $Pruebas/Dicho
@onready var guia: Guia = $Guia
@onready var tabernera: Parroquiano = $Tabernera
@onready var clientes: Array[Parroquiano] = [$Etilio, $Posfacio]

var _tween_dicho: Tween


func _ready() -> void:
	super()
	# Se entra sin dios, salvo si se vuelve de entrenar.
	jugador.dios = dios_elegido
	for cliente in clientes:
		cliente.jurado = cliente.dios == dios_elegido
	jugador.desarmado = true
	limitar_camara(($Fondo as Sprite2D).texture.get_size())
	$Interfaz.monedas = Progreso.monedas
	for cliente in clientes:
		cliente.atencion.acercado.connect(decir.bind(cliente.frase))
		cliente.atencion.usada.connect(_hablar_con.bind(cliente))
	tabernera.atencion.acercado.connect(decir.bind(tabernera.frase))
	tabernera.atencion.usada.connect(_comprar)
	$Salida.usada.connect(_salir_a_las_calles)
	$Entrenamiento.usada.connect(_entrenar)
	guia.saltada.connect(_avanzar.bind(Progreso.Tutorial.HECHO))
	_guiar()
	if Progreso.tutorial == Progreso.Tutorial.HECHO and not dios_elegido:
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
	if Progreso.tutorial == Progreso.Tutorial.JURAR:
		Progreso.avanzar_tutorial(Progreso.Tutorial.PODERES)
	_guiar()
	decir("Has jurado a %s" % dios.nombre)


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
			if Progreso.tutorial == Progreso.Tutorial.COMPRAR:
				_avanzar(Progreso.Tutorial.SALIR)
		elif not Progreso.al_maximo(mejora):
			decir("No te llega. Vuelve con más monedas.")
			return


func _salir_a_las_calles() -> void:
	if dios_elegido:
		if Progreso.tutorial != Progreso.Tutorial.HECHO:
			Progreso.avanzar_tutorial(Progreso.Tutorial.HECHO)
		ir_a(calles)
	else:
		decir(SIN_DIOS)


func _entrenar() -> void:
	var toca := Progreso.tutorial == Progreso.Tutorial.PODERES and dios_elegido
	ir_a(practica if toca else otra_sala)


## Solo para probar: 5 repite el tutorial.
func _unhandled_key_input(evento: InputEvent) -> void:
	super(evento)
	var tecla := evento as InputEventKey
	if tecla.pressed and not tecla.echo and tecla.physical_keycode == KEY_5:
		dios_elegido = null
		Progreso.avanzar_tutorial(Progreso.Tutorial.PELEAR)
		ir_a(practica)


func _avanzar(hasta: Progreso.Tutorial) -> void:
	Progreso.avanzar_tutorial(hasta)
	_guiar()


## Enseña el paso del tutorial que toca. Si se cerró el juego a medias, hay que
## volver a jurar antes de seguir.
func _guiar() -> void:
	var paso := Progreso.tutorial
	$Pruebas/Opciones.visible = paso == Progreso.Tutorial.HECHO
	# Lo que dicen va arriba mientras el cartel del tutorial ocupa abajo.
	dicho.position.y = 164.0 if paso == Progreso.Tutorial.HECHO else 42.0
	if paso == Progreso.Tutorial.HECHO:
		guia.hide()
		return
	if not dios_elegido:
		paso = Progreso.Tutorial.JURAR
	guia.ensenar(GUIA[paso], _senalar.bind(paso))


func _senalar(paso: Progreso.Tutorial) -> Vector2:
	match paso:
		Progreso.Tutorial.JURAR:
			var cerca := clientes[0]
			for cliente in clientes:
				if jugador.position.distance_to(cliente.position) < jugador.position.distance_to(cerca.position):
					cerca = cliente
			return cerca.position + Vector2(0, -98)
		Progreso.Tutorial.PODERES:
			return $Entrenamiento.position + Vector2(0, -14)
		Progreso.Tutorial.COMPRAR:
			return tabernera.position + Vector2(0, -40)
	return $Salida.position + Vector2(0, -14)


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
