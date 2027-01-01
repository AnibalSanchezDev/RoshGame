extends SceneTree
## Prueba automática de las mejoras de los poderes y de los eventos que las dan.
## Uso: godot --headless --fixed-fps 60 --path . --script tests/prueba_mejoras.gd

var fallos := 0
var partida: Partida
var pj: Jugador
var calle: Calle


func _initialize() -> void:
	# Sin las mejoras de la partida guardada de verdad.
	Progreso.ruta = "user://sin_progreso.cfg"
	Progreso.cargar()
	Progreso.tutorial = Progreso.Tutorial.HECHO
	_probar()


func _probar() -> void:
	partida = load("res://escenas/salas/partida.tscn").instantiate()
	partida.semilla = 7
	root.add_child(partida)
	await _esperar(5)
	pj = partida.jugador
	calle = partida.calle
	await _probar_traca()
	await _probar_guardia()
	await _probar_ronda()
	await _probar_resacon()
	await _probar_a_lo_grande()
	await _probar_a_la_espera()
	await _probar_altar()
	await _probar_adivina()
	await _probar_reto()
	print("TODO CORRECTO" if fallos == 0 else "FALLOS: %d" % fallos)
	quit(mini(fallos, 1))


func _probar_traca() -> void:
	await _con("etilio", "traca")
	_comprobar(pj.carga.poderes[0].icono == pj.mejoras[0].icono, "el icono del poder cambia")
	_comprobar(pj.dios.poderes[0].accion.golpe_al_irse == null, "el poder original no se toca")
	var muneco := await _muneco(pj.position + Vector2(30, 0))
	await _pulsar("poder_1")
	await _esperar(10)
	_comprobar(get_nodes_in_group("vecinos_aliados").size() == 4, "con Traca final salen los cuatro vecinos")
	# Se van todos a la vez, junto al muñeco.
	var antes: int = muneco.vida.actual
	for vecino: Vecino in get_nodes_in_group("vecinos_aliados"):
		vecino.position = muneco.position + Vector2(-12, 0)
		vecino.irse()
	await _esperar(12)
	_comprobar(muneco.vida.actual <= antes - 8, "al irse estallan y hacen daño")
	await _esperar(60)
	_comprobar(partida.find_children("*", "Estallido", false, false).is_empty(), "la traca desaparece")


func _probar_guardia() -> void:
	await _con("posfacio", "guardia")
	pj.vida.actual = 3
	await _pulsar("poder_1")
	await _esperar(40)
	_comprobar(pj.vida.actual == 4, "Guardia de fiesta cura 1")
	var lejos := 0.0
	for vecino: Vecino in get_nodes_in_group("vecinos_aliados"):
		lejos = maxf(lejos, vecino.position.distance_to(pj.position))
	_comprobar(lejos < 40.0, "los vecinos se quedan alrededor")
	pj.vida.invulnerable = false
	pj.vida.recibir(_golpe(1), Vector2.RIGHT)
	_comprobar(pj.vida.actual == 4 and pj.estado == Jugador.Estado.LIBRE, "un vecino para el golpe")
	await _esperar(40)
	_comprobar(_vecinos() == 3, "y ese vecino se va")
	for i in 3:
		pj.vida.invulnerable = false
		pj.vida.recibir(_golpe(1), Vector2.RIGHT)
	pj.vida.invulnerable = false
	pj.vida.recibir(_golpe(1), Vector2.RIGHT)
	_comprobar(pj.vida.actual == 3, "sin vecinos, el golpe duele")


func _probar_ronda() -> void:
	await _con("etilio", "ronda")
	var muneco := await _muneco(pj.position + Vector2(90, 0))
	await _pulsar("poder_2")
	await _esperar(50)
	var niebla := _niebla()
	_comprobar(niebla != null and niebla.position.distance_to(muneco.position) < 30.0, "Ronda volando deja la niebla donde se rompe")
	_comprobar(muneco.mareo.activo, "y marea al que está lejos")


func _probar_resacon() -> void:
	await _con("etilio", "resacon")
	await _pulsar("poder_2")
	await _esperar(15)
	pj.position += Vector2(60, 0)
	await _esperar(3)
	var niebla := _niebla()
	_comprobar(niebla != null and niebla.position.distance_to(pj.position) < 3.0, "con Resacón la niebla va contigo")


func _probar_a_lo_grande() -> void:
	await _con("posfacio", "a_lo_grande")
	pj.arma = load("res://datos/armas/baston.tres")
	var muneco := await _muneco(pj.position + Vector2(22, 0))
	await _orientar("mover_derecha")
	pj.position = muneco.position + Vector2(-22, 0)
	await _pulsar("atacar")
	await _esperar(40)
	_comprobar(muneco.vida.actual == muneco.vida.maxima - 1, "el golpe normal quita 1")
	await _pulsar("poder_2")
	await _esperar(90)
	_comprobar(muneco.vida.actual == muneco.vida.maxima - 3, "A lo grande lo repite con el doble")


func _probar_a_la_espera() -> void:
	await _con("posfacio", "a_la_espera")
	pj.arma = load("res://datos/armas/baston.tres")
	await _orientar("mover_derecha")
	await _pulsar("atacar")
	await _esperar(40)
	await _pulsar("poder_2")
	await _esperar(150)
	var ecos := partida.find_children("*", "Eco", false, false)
	_comprobar(ecos.size() == 1, "A la espera se queda plantado")
	# Por detrás de donde miraba el golpe: se gira hacia quien llega.
	var eco: Eco = ecos[0]
	var muneco := await _muneco(eco.position + Vector2(-22, 0))
	await _esperar(30)
	_comprobar(muneco.vida.actual == muneco.vida.maxima - 1, "y salta cuando alguien se acerca")


func _probar_altar() -> void:
	await _con("etilio", "")
	var evento := await _ir_al_evento("altar")
	_comprobar(partida.calle.casilla.limpia and evento.atencion.cartel.visible, "al acercarse a un evento sale su cartel")
	await _pulsar("atacar")
	await _esperar(20)
	_comprobar(partida.panel.visible and paused, "se abre el menú y el juego se para")
	_comprobar(partida.calle.casilla.oferta.size() == 2, "el altar ofrece dos mejoras")
	var oferta := partida.calle.casilla.oferta.duplicate()
	await _pulsar("esquivar")
	await _esperar(3)
	_comprobar(not partida.panel.visible and not paused and pj.mejoras.is_empty(), "se puede salir sin elegir")
	await _esperar(20)
	await _pulsar("atacar")
	await _esperar(20)
	_comprobar(partida.calle.casilla.oferta == oferta, "al volver ofrece lo mismo")
	await _pulsar("mover_derecha")
	await _esperar(3)
	await _pulsar("atacar")
	await _esperar(5)
	_comprobar(pj.mejoras.size() == 1 and pj.mejoras[0] == oferta[1], "se queda la segunda tarjeta")
	_comprobar(pj.estado == Jugador.Estado.LIBRE, "elegir no lanza un ataque")
	_comprobar(partida.calle.casilla.evento_hecho and not evento.marca.visible, "el evento se gasta")
	_comprobar(pj.mejoras_posibles().all(func(m: Mejora) -> bool: return m.poder != oferta[1].poder), "ese poder ya no se vuelve a ofrecer")
	await _esperar(20)
	await _pulsar("atacar")
	await _esperar(3)
	_comprobar(pj.estado == Jugador.Estado.ATACANDO, "y el botón vuelve a atacar")


func _probar_adivina() -> void:
	await _con("etilio", "")
	await _ir_al_evento("adivina")
	pj.vida.actual = 1
	await _pulsar("atacar")
	await _esperar(20)
	_comprobar(not partida.panel.visible, "sin vida para pagar no se abre")
	pj.vida.actual = 4
	await _pulsar("atacar")
	await _esperar(20)
	_comprobar(partida.calle.casilla.oferta.size() == 3, "la bola enseña las tres")
	await _pulsar("atacar")
	await _esperar(5)
	_comprobar(pj.vida.actual == 3 and pj.mejoras.size() == 1, "y cuesta 1 de vida")


func _probar_reto() -> void:
	await _con("posfacio", "")
	var evento := await _ir_al_evento("reto")
	await _pulsar("atacar")
	await _esperar(5)
	_comprobar(partida.calle.enemigos().size() == 2 and not partida.calle.casilla.limpia, "el reto saca enemigos y cierra las salidas")
	pj._inmune = 99.0
	for i in 8:
		await _esperar(40)
		if partida.calle.casilla.limpia:
			break
		for enemigo in partida.calle.enemigos():
			enemigo.vida.recibir(_golpe(99), Vector2.RIGHT)
		await _esperar(35)
	_comprobar(partida.calle.casilla.limpia and evento.marca.visible, "al ganarlo se puede elegir")
	pj.position = evento.position + Vector2(0, 20)
	await _esperar(5)
	await _pulsar("atacar")
	await _esperar(20)
	await _pulsar("atacar")
	await _esperar(5)
	_comprobar(pj.mejoras.size() == 1, "y da la mejora")
	partida.nueva()
	await _esperar(3)
	_comprobar(pj.mejoras.is_empty() and pj.carga.poderes[0] == pj.dios.poderes[0], "una partida nueva empieza sin mejoras")


# --- Ayudas ---

## Empieza de cero en la primera calle con ese dios y esa mejora.
func _con(dios: String, mejora: String) -> void:
	for grupo in ["vecinos_aliados", "objetivos"]:
		for nodo in get_nodes_in_group(grupo):
			(nodo if grupo == "vecinos_aliados" else nodo.get_parent()).queue_free()
	pj.dios = load("res://datos/dioses/%s.tres" % dios)
	partida.nueva()
	calle = partida.calle
	await _esperar(75)
	pj.revivir(Vector2(150, 190))
	pj.carga.energia = 100.0
	if mejora:
		pj.mejorar(load("res://datos/mejoras/%s.tres" % mejora))
	await _esperar(3)


func _muneco(sitio: Vector2) -> Node2D:
	var muneco: Node2D = load("res://escenas/entrenamiento/muneco.tscn").instantiate()
	muneco.position = sitio
	calle.add_child(muneco)
	muneco.vida.maxima = 30
	muneco.vida.llenar()
	await _esperar(3)
	return muneco


func _ir_al_evento(nombre: String) -> Evento:
	var casilla: Mapa.Casilla
	for otra: Mapa.Casilla in partida.mapa.casillas.values():
		if otra.tipo == Mapa.Tipo.EVENTO:
			casilla = otra
	casilla.evento = load("res://escenas/eventos/%s.tscn" % nombre)
	partida._entrar(casilla, casilla.puertas[0])
	await _esperar(3)
	var evento: Evento = partida.calle.find_children("*", "Evento", false, false)[0]
	pj.position = evento.position + Vector2(0, 20)
	await _esperar(5)
	return evento


func _niebla() -> Niebla:
	var nieblas := partida.find_children("*", "Niebla", false, false)
	return nieblas[0] if nieblas else null


func _vecinos() -> int:
	return get_nodes_in_group("vecinos_aliados").filter(
		func(nodo: Vecino) -> bool: return not nodo.se_va).size()


func _orientar(accion: String) -> void:
	Input.action_press(accion)
	await _esperar(3)
	Input.action_release(accion)
	await _esperar(2)


func _pulsar(accion: String) -> void:
	Input.action_press(accion)
	await _esperar(2)
	Input.action_release(accion)
	await _esperar(1)


func _golpe(dano: int) -> Golpe:
	var golpe := Golpe.new()
	golpe.dano = dano
	return golpe


func _esperar(fotogramas: int) -> void:
	for i in fotogramas:
		await physics_frame


func _comprobar(correcto: bool, texto: String) -> void:
	print("  bien   " if correcto else "  FALLO  ", texto)
	if not correcto:
		fallos += 1
