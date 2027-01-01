extends SceneTree
## Prueba automática del tutorial entero, jugándolo con los botones.
## Uso: godot --headless --fixed-fps 60 --path . --script tests/prueba_tutorial.gd

const RUTA := "user://tutorial_de_prueba.cfg"
const INICIO := "res://escenas/tutorial/inicio.tscn"

var fallos := 0
var pj: Jugador


func _initialize() -> void:
	# Otro archivo, para no tocar la partida guardada de verdad.
	Progreso.ruta = RUTA
	_empezar_de_cero()
	_probar()


func _probar() -> void:
	await _probar_pelea()
	await _probar_taberna()
	await _probar_poderes()
	await _probar_compra()
	await _probar_cierre_a_medias()
	await _probar_saltar()
	DirAccess.remove_absolute(RUTA)
	print("TODO CORRECTO" if fallos == 0 else "FALLOS: %d" % fallos)
	quit(mini(fallos, 1))


func _probar_pelea() -> void:
	await _abrir(INICIO)
	var sala := current_scene as Practica
	_comprobar(sala != null, "la primera vez se empieza por el tutorial")
	pj = sala.jugador
	_comprobar(sala.leccion == &"andar" and pj.dios == null and pj.arma == Sala.BASTON, "con un bastón y sin dios")
	_comprobar(sala.guia.visible and "WASD" in sala.guia.texto.text, "el cartel dice qué tecla usar")
	var boton := InputEventJoypadButton.new()
	sala.guia._input(boton)
	_comprobar("stick" in sala.guia.texto.text, "y con mando dice el botón del mando")
	sala.guia._input(InputEventKey.new())

	await _pulsar("esquivar")
	_comprobar(sala.leccion == &"andar", "solo cuenta lo que se está enseñando")
	await _hasta(Practica.PRIMER_SITIO)
	await _siguiente(sala, &"pegar")
	_comprobar(sala.leccion == &"pegar", "al llegar a la señal se pasa a pegar")
	await _hasta(Vector2(128, 138))
	for i in 3:
		await _pulsar("atacar")
		await _esperar(16)
	await _siguiente(sala, &"esquivar")
	_comprobar(sala.leccion == &"esquivar", "tres golpes al muñeco y se pasa a esquivar")
	for i in 2:
		await _pulsar("esquivar")
		await _esperar(50)
	await _siguiente(sala, &"poste")
	_comprobar(sala.leccion == &"poste", "y luego al poste")

	pj.position = Vector2(326, 226)
	await _girar(sala, false)
	_comprobar(sala._llevas == 0 and pj.vida.actual == pj.vida.maxima, "si te da no cuenta, pero no caes")
	for i in 2:
		pj.position = Vector2(326, 226)
		await _girar(sala, true)
	await _hasta_que(func() -> bool: return current_scene is Taberna, 400)
	_comprobar(current_scene is Taberna and Progreso.tutorial == Progreso.Tutorial.JURAR, "al esquivarlo dos veces se va a la taberna")


func _probar_taberna() -> void:
	await _esperar(5)
	var taberna := current_scene as Taberna
	pj = taberna.jugador
	_comprobar("dios" in taberna.guia.texto.text and taberna.guia.senal.visible, "allí señala a los dioses")
	await _ir_a(Vector2(400, 66))
	await _pulsar("atacar")
	_comprobar(current_scene == taberna, "sin jurar no se sale")
	await _jurar(taberna)
	_comprobar(Progreso.tutorial == Progreso.Tutorial.PODERES and "izquierda" in taberna.guia.texto.text, "al jurar manda a probar los poderes")
	await _ir_a(Vector2(80, 66))
	await _pulsar("atacar")
	await _esperar(5)


func _probar_poderes() -> void:
	var sala := current_scene as Practica
	_comprobar(sala != null and sala.leccion == &"energia", "en la sala enseña la energía")
	pj = sala.jugador
	_comprobar(pj.dios == Sala.DIOSES[1] and pj.carga.energia == 0.0, "con lo que da el dios y la barra vacía")
	await _ir_a(Vector2(128, 142))
	pj.frente = Vector2.UP
	for i in 60:
		if sala.leccion != &"energia":
			break
		await _pulsar("atacar")
		await _esperar(40)
	await _siguiente(sala, &"poder_1")
	_comprobar(sala.leccion == &"poder_1", "se llena acertando con el báculo")
	await _pulsar("poder_1")
	await _siguiente(sala, &"poder_2")
	_comprobar("Recuerdo" in sala.guia.texto.text, "después del primer poder viene el segundo")
	await _pulsar("poder_2")
	await _hasta_que(func() -> bool: return current_scene is Taberna, 400)
	_comprobar(current_scene is Taberna and Progreso.tutorial == Progreso.Tutorial.COMPRAR, "y se vuelve a la taberna")


func _probar_compra() -> void:
	var taberna := current_scene as Taberna
	pj = taberna.jugador
	_comprobar(pj.dios == Sala.DIOSES[1] and taberna.clientes[1].jurado, "sin tener que jurar otra vez")
	_comprobar(Progreso.monedas == Progreso.REGALO, "la tabernera regala monedas")
	await _ir_a(taberna.tabernera.atencion.global_position + Vector2(0, 14))
	await _pulsar("atacar")
	await _esperar(15)
	await _pulsar("mover_izquierda")
	await _pulsar("atacar")
	await _esperar(15)
	await _pulsar("esquivar")
	_comprobar(Progreso.nivel(Progreso.MEJORAS[2]) == 1 and Progreso.tutorial == Progreso.Tutorial.SALIR, "que llegan para una mejora")
	await _esperar(12)
	await _ir_a(Vector2(400, 66))
	await _pulsar("atacar")
	await _esperar(5)
	var partida := current_scene as Partida
	_comprobar(partida != null and Progreso.tutorial == Progreso.Tutorial.HECHO, "al salir a las calles se acaba")
	_comprobar(partida.aviso.text == Partida.CONSEJOS[Mapa.Tipo.INICIO], "la primera partida da consejos")
	Progreso.cargar()
	_comprobar(Progreso.tutorial == Progreso.Tutorial.HECHO and Progreso.regalo_dado, "y queda guardado")
	await _abrir(INICIO)
	_comprobar(current_scene is Taberna and not current_scene.guia.visible, "la próxima vez se empieza en la taberna")
	Progreso.avanzar_tutorial(Progreso.Tutorial.COMPRAR)
	_comprobar(Progreso.monedas == 0 and Progreso.tutorial == Progreso.Tutorial.SALIR, "al repetirlo no regala más monedas")


func _probar_cierre_a_medias() -> void:
	_empezar_de_cero()
	Progreso.avanzar_tutorial(Progreso.Tutorial.PODERES)
	Sala.dios_elegido = null
	await _abrir(INICIO)
	var taberna := current_scene as Taberna
	_comprobar(taberna.guia.texto.text.contains("dios"), "si se cerró a medias, pide jurar otra vez")
	pj = taberna.jugador
	await _jurar(taberna)
	_comprobar("izquierda" in taberna.guia.texto.text, "y sigue por donde iba")


func _probar_saltar() -> void:
	_empezar_de_cero()
	Sala.dios_elegido = null
	await _abrir(INICIO)
	await _pulsar("saltar")
	_comprobar(current_scene is Practica, "un toque no se lo salta")
	Input.action_press("saltar")
	await _esperar(70)
	Input.action_release("saltar")
	_comprobar(current_scene is Taberna and Progreso.tutorial == Progreso.Tutorial.HECHO, "manteniendo el botón sí")


# --- Ayudas ---

func _empezar_de_cero() -> void:
	if FileAccess.file_exists(RUTA):
		DirAccess.remove_absolute(RUTA)
	Progreso.cargar()


func _abrir(escena: String) -> void:
	change_scene_to_file(escena)
	await _esperar(8)


func _siguiente(sala: Practica, cual: StringName) -> void:
	await _hasta_que(func() -> bool: return sala.leccion == cual, 120)


## Espera a que el poste gire una vez. Si toca, esquiva justo antes del golpe.
func _girar(sala: Practica, esquivando: bool) -> void:
	var poste := sala.estafermo
	await _hasta_que(func() -> bool: return poste.estado == Estafermo.Estado.AVISO, 200)
	await _esperar(46)
	if esquivando:
		await _hacia("mover_izquierda", 2)
		Input.action_press("mover_izquierda")
		await _pulsar("esquivar")
		Input.action_release("mover_izquierda")
	await _hasta_que(func() -> bool: return poste.estado == Estafermo.Estado.DESCANSO, 100)
	await _esperar(20)


func _jurar(taberna: Taberna) -> void:
	await _ir_a(taberna.clientes[1].atencion.global_position + Vector2(0, 14))
	await _esperar(12)
	await _pulsar("atacar")
	await _esperar(15)
	await _pulsar("atacar")
	await _esperar(15)


func _hasta_que(listo: Callable, maximo: int) -> void:
	for i in maximo:
		if listo.call():
			return
		await physics_frame


func _hasta(punto: Vector2) -> void:
	for i in 300:
		var falta := punto - pj.position
		if falta.length() < 4.0:
			break
		_apretar("mover_izquierda", falta.x < -2.0)
		_apretar("mover_derecha", falta.x > 2.0)
		_apretar("mover_arriba", falta.y < -2.0)
		_apretar("mover_abajo", falta.y > 2.0)
		await physics_frame
	for accion: String in ["mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo"]:
		Input.action_release(accion)


func _apretar(accion: String, si: bool) -> void:
	if si:
		Input.action_press(accion)
	else:
		Input.action_release(accion)


func _hacia(accion: String, fotogramas: int) -> void:
	Input.action_press(accion)
	await _esperar(fotogramas)
	Input.action_release(accion)


func _ir_a(punto: Vector2) -> void:
	pj.position = punto
	await _esperar(5)


func _pulsar(accion: String) -> void:
	Input.action_press(accion)
	await _esperar(3)
	Input.action_release(accion)
	await _esperar(3)


func _esperar(fotogramas: int) -> void:
	for i in fotogramas:
		await physics_frame


func _comprobar(correcto: bool, texto: String) -> void:
	print("  bien   " if correcto else "  FALLO  ", texto)
	if not correcto:
		fallos += 1
