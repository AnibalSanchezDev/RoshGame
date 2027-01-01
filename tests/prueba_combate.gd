extends SceneTree
## Prueba automática del movimiento, la esquiva y el ataque en la sala de pruebas.
## Uso: godot --headless --fixed-fps 60 --path . --script tests/prueba_combate.gd

var fallos := 0
var sala: Node2D
var pj: Jugador


func _initialize() -> void:
	_probar()


func _probar() -> void:
	sala = load("res://escenas/salas/sala_pruebas.tscn").instantiate()
	root.add_child(sala)
	pj = sala.get_node("Jugador")
	await _esperar(5)
	await _probar_botones()
	await _probar_movimiento()
	await _probar_jarra()
	await _probar_ataque()
	await _probar_esquiva()
	await _probar_estafermo()
	print("TODO CORRECTO" if fallos == 0 else "FALLOS: %d" % fallos)
	quit(mini(fallos, 1))


func _probar_botones() -> void:
	var teclas := {
		"mover_izquierda": [KEY_A, KEY_LEFT], "mover_derecha": [KEY_D, KEY_RIGHT],
		"mover_arriba": [KEY_W, KEY_UP], "mover_abajo": [KEY_S, KEY_DOWN],
		"atacar": [KEY_J], "esquivar": [KEY_SPACE, KEY_K],
	}
	for accion: String in teclas:
		for tecla: Key in teclas[accion]:
			var evento := InputEventKey.new()
			evento.physical_keycode = tecla
			evento.pressed = true
			_comprobar(evento.is_action(accion), "%s funciona con %s" % [accion, OS.get_keycode_string(tecla)])
	var raton := InputEventMouseButton.new()
	raton.button_index = MOUSE_BUTTON_LEFT
	_comprobar(raton.is_action("atacar"), "atacar funciona con el ratón")
	for par: Array in [["atacar", JOY_BUTTON_X], ["esquivar", JOY_BUTTON_A]]:
		var boton := InputEventJoypadButton.new()
		boton.button_index = par[1]
		_comprobar(boton.is_action(par[0]), "%s funciona con el mando" % par[0])


func _probar_movimiento() -> void:
	var centro := Vector2(240, 200)
	for caso: Array in [
		["mover_derecha", Vector2.RIGHT, "andar_lado"], ["mover_izquierda", Vector2.LEFT, "andar_lado"],
		["mover_abajo", Vector2.DOWN, "andar_abajo"], ["mover_arriba", Vector2.UP, "andar_arriba"],
	]:
		await _colocar(centro)
		Input.action_press(caso[0])
		await _esperar(30)
		var animacion := pj.sprite.animation
		Input.action_release(caso[0])
		var avance := pj.position - centro
		_comprobar(avance.normalized().is_equal_approx(caso[1]) and absf(avance.length() - 42.5) < 3.0, "%s avanza bien" % caso[0])
		_comprobar(animacion == caso[2], "%s usa %s" % [caso[0], caso[2]])
	await _colocar(centro)
	Input.action_press("mover_derecha")
	Input.action_press("mover_abajo")
	await _esperar(5)
	_comprobar(pj.velocity.length() <= pj.velocidad + 0.1, "en diagonal no corre más")
	await _esperar(600)
	Input.action_release("mover_derecha")
	Input.action_release("mover_abajo")
	_comprobar(Rect2(0, 52, 480, 236).has_point(pj.position), "las paredes lo frenan")


func _probar_jarra() -> void:
	var muneco: Node2D = sala.get_node("Muneco1")
	var vida: Vida = muneco.get_node("Vida")
	_comprobar(pj.arma.nombre == "Jarra", "empieza con la jarra")

	# Mira a la izquierda, pero el muñeco está a la derecha.
	await _colocar(muneco.position + Vector2(-60, 10))
	await _orientar("mover_izquierda")
	await _pulsar("atacar")
	await _esperar(50)
	_comprobar(vida.actual == vida.maxima - 1, "al más cercano: la jarra va sola y da una vez")
	_comprobar(sala.find_children("*", "Proyectil", false, false).is_empty(), "la jarra rota desaparece")

	vida.llenar()
	pj.apuntado = Jugador.Apuntado.AL_FRENTE
	await _orientar("mover_izquierda")
	await _pulsar("atacar")
	await _esperar(60)
	_comprobar(vida.actual == vida.maxima, "al frente: sale hacia donde mira")

	pj.apuntado = Jugador.Apuntado.LIBRE
	pj._usa_mando = true
	Input.action_press("apuntar_derecha")
	await _pulsar("atacar")
	await _esperar(50)
	Input.action_release("apuntar_derecha")
	_comprobar(vida.actual == vida.maxima - 1, "libre: sale hacia donde apunta el stick")

	vida.llenar()
	pj.apuntado = Jugador.Apuntado.MAS_CERCANO
	pj.arma = load("res://datos/armas/baston.tres")


func _probar_ataque() -> void:
	var muneco: Node2D = sala.get_node("Muneco1")
	var vida: Vida = muneco.get_node("Vida")
	await _colocar(muneco.position + Vector2(-22, 0))
	await _orientar("mover_izquierda")
	pj.position = muneco.position + Vector2(-22, 0)
	await _pulsar("atacar")
	await _esperar(60)
	_comprobar(vida.actual == vida.maxima, "de espaldas no le da")

	await _orientar("mover_derecha")
	pj.position = muneco.position + Vector2(-22, 0)
	await _pulsar("atacar")
	await _esperar(60)
	_comprobar(vida.actual == vida.maxima - 1, "un ataque le da una sola vez")

	# Tres pulsaciones seguidas: 1 + 1 + 2 de daño.
	vida.llenar()
	pj.position = muneco.position + Vector2(-22, 0)
	for i in 3:
		await _pulsar("atacar")
		await _esperar(17)
	_comprobar(pj.efecto.animation == "giro", "el tercer ataque seguido es el giro")
	await _esperar(60)
	_comprobar(vida.actual == vida.maxima - 4, "la cadena completa hace 4 de daño")

	# Cuatro veces el giro lo rompe; luego vuelve cuando el jugador se aparta.
	var golpe := Golpe.new()
	golpe.dano = 99
	vida.recibir(golpe, Vector2.RIGHT)
	_comprobar(not muneco.get_node("Sprite").visible, "sin vida, el muñeco se rompe")
	pj.position = Vector2(240, 200)
	await _esperar(130)
	_comprobar(muneco.get_node("Sprite").visible and vida.actual == vida.maxima, "el muñeco vuelve")


func _probar_esquiva() -> void:
	await _colocar(Vector2(240, 200))
	await _orientar("mover_derecha")
	var inicio := pj.position
	await _pulsar("esquivar")
	_comprobar(pj.estado == Jugador.Estado.ESQUIVANDO, "empieza a esquivar")
	_comprobar(not pj.vida.recibir(Golpe.new(), Vector2.LEFT), "esquivando no le hacen daño")
	await _esperar(20)
	var distancia := pj.position.x - inicio.x
	_comprobar(distancia > 35.0 and distancia < 65.0, "la esquiva avanza %d píxeles" % distancia)
	await _pulsar("atacar")
	await _esperar(3)
	_comprobar(pj.estado == Jugador.Estado.ATACANDO, "ataca después de esquivar")
	await _esperar(15)
	await _pulsar("atacar")
	await _pulsar("esquivar")
	await _esperar(2)
	_comprobar(pj.estado == Jugador.Estado.ESQUIVANDO, "la esquiva corta el ataque")
	await _esperar(60)


func _probar_estafermo() -> void:
	var estafermo: Node2D = sala.get_node("Estafermo")
	var dentro := estafermo.position + Vector2(-28, 0)
	await _acercarse(estafermo, dentro)
	while estafermo.estado != 1:
		await physics_frame
	_comprobar(pj.vida.actual == 5, "avisa antes de golpear")
	await _esperar(75)
	_comprobar(pj.vida.actual == 4, "si te quedas dentro, quita 1 de vida")

	await _acercarse(estafermo, dentro)
	while estafermo.estado != 1:
		await physics_frame
	await _esperar(48)
	Input.action_press("mover_izquierda")
	await _pulsar("esquivar")
	await _esperar(40)
	Input.action_release("mover_izquierda")
	_comprobar(pj.vida.actual == 5, "si esquivas a tiempo, no te da")

	await _esperar(70)
	var golpe := Golpe.new()
	golpe.dano = 99
	pj.vida.invulnerable = false
	pj.vida.recibir(golpe, Vector2.RIGHT)
	_comprobar(pj.estado == Jugador.Estado.CAIDO, "sin vida, cae")
	await _esperar(70)
	_comprobar(pj.vida.actual == 5 and pj.estado == Jugador.Estado.LIBRE, "vuelve a empezar con toda la vida")


## Espera lejos a que el estafermo descanse y entra justo antes de que avise.
func _acercarse(estafermo: Node2D, punto: Vector2) -> void:
	await _colocar(Vector2(100, 200))
	while estafermo.estado != 0:
		await physics_frame
	pj.vida.llenar()
	await _colocar(punto)


## Lo deja quieto en un punto, sin inmunidad ni cadena pendiente.
func _colocar(punto: Vector2) -> void:
	await _esperar(70)
	pj.position = punto
	await _esperar(3)


func _orientar(accion: String) -> void:
	Input.action_press(accion)
	await _esperar(3)
	Input.action_release(accion)
	await _esperar(2)


func _pulsar(accion: String) -> void:
	Input.action_press(accion)
	await _esperar(2)
	Input.action_release(accion)


func _esperar(fotogramas: int) -> void:
	for i in fotogramas:
		await physics_frame


func _comprobar(correcto: bool, texto: String) -> void:
	print("  bien   " if correcto else "  FALLO  ", texto)
	if not correcto:
		fallos += 1
