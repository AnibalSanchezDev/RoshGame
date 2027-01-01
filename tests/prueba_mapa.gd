extends SceneTree
## Prueba automática del mapa al azar, las puertas y el paso de una calle a otra.
## Uso: godot --headless --fixed-fps 60 --path . --script tests/prueba_mapa.gd

const MAPAS := 300

var fallos := 0
var zona: Zona = load("res://datos/zonas/calles_del_pueblo.tres")
var partida: Partida
var pj: Jugador
## Veces que se ha acabado en una calle que no tocaba.
var saltos := 0


func _initialize() -> void:
	# Sin las mejoras de la partida guardada de verdad.
	Progreso.ruta = "user://sin_progreso.cfg"
	Progreso.cargar()
	Progreso.tutorial = Progreso.Tutorial.HECHO
	_probar()


func _probar() -> void:
	_probar_generador()
	await _probar_calles()
	await _probar_partida()
	print("TODO CORRECTO" if fallos == 0 else "FALLOS: %d" % fallos)
	quit(mini(fallos, 1))


func _probar_generador() -> void:
	var problemas := {}
	var formas := {}
	var lejos := 99
	for semilla in range(1, MAPAS + 1):
		var mapa := Mapa.generar(zona, semilla)
		if mapa == null:
			problemas["sin mapa"] = semilla
			continue
		if mapa.casillas.size() != zona.cuantas:
			problemas["número de calles"] = semilla
		var jefes := 0
		var eventos := 0
		for casilla: Mapa.Casilla in mapa.casillas.values():
			jefes += int(casilla.tipo == Mapa.Tipo.JEFE)
			if casilla.tipo != Mapa.Tipo.INICIO and casilla.distancia == 0:
				problemas["calle sin camino"] = semilla
			eventos += int(casilla.evento != null)
			if (casilla.evento != null) != (casilla.tipo == Mapa.Tipo.EVENTO) or casilla.evento and casilla.distancia < 2:
				problemas["eventos"] = semilla
			if (casilla.encuentro != null) != (casilla.tipo == Mapa.Tipo.CALLE):
				problemas["encuentros"] = semilla
			for direccion in casilla.puertas:
				var otra := mapa.vecina(casilla, direccion)
				if otra == null or not -direccion in otra.puertas:
					problemas["puerta sin otro lado"] = semilla
				if not direccion in Mapa.puertas_de(casilla.escena):
					problemas["calle sin esa puerta"] = semilla
		if eventos != zona.cuantos_eventos:
			problemas["número de eventos"] = semilla
		if jefes != 1 or mapa.jefe.puertas.size() != 1 or mapa.jefe.escena != zona.final:
			problemas["jefe"] = semilla
		lejos = mini(lejos, mapa.jefe.distancia)
		formas[_huella(mapa)] = true
	_comprobar(problemas.is_empty(), "%d mapas bien montados %s" % [MAPAS, problemas if problemas else ""])
	_comprobar(lejos >= 3, "el jefe queda al menos a %d calles" % lejos)
	_comprobar(formas.size() > MAPAS * 0.9, "casi todos son distintos (%d)" % formas.size())
	_comprobar(_huella(Mapa.generar(zona, 7)) == _huella(Mapa.generar(zona, 7)), "la misma semilla repite el mapa")


func _huella(mapa: Mapa) -> String:
	var texto := ""
	for casilla: Mapa.Casilla in mapa.casillas.values():
		texto += "%s%s" % [casilla.sitio, casilla.escena.resource_path.get_file()]
	return texto


## En cada calle: los enemigos salen en sitio libre y se llega andando a todo.
func _probar_calles() -> void:
	for escena: PackedScene in [zona.inicio, zona.final] + zona.calles:
		var nombre := escena.resource_path.get_file().get_basename()
		var mundo := Node2D.new()
		root.add_child(mundo)
		var calle: Calle = escena.instantiate()
		var casilla := Mapa.Casilla.new()
		casilla.limpia = true
		calle.preparar(casilla, null)
		mundo.add_child(calle)
		await _esperar(3)
		var libres := _sitios_alcanzables(calle)
		var mal: Array[String] = []
		for punto: Marker2D in calle.get_node("Enemigos").get_children():
			if not _cerca_de(punto.position, libres):
				mal.append(punto.name)
		if calle.has_node("Evento") and not _cerca_de(calle.get_node("Evento").position, libres):
			mal.append("Evento")
		for puerta in calle.puertas:
			if not _cerca_de(puerta.entrada(), libres):
				mal.append(puerta.name)
		_comprobar(mal.is_empty(), "%s: se llega a todos los puntos %s" % [nombre, mal if mal else ""])
		mundo.queue_free()
		await _esperar(2)


func _sitios_alcanzables(calle: Calle) -> Dictionary:
	var espacio := calle.get_world_2d().direct_space_state
	var consulta := PhysicsShapeQueryParameters2D.new()
	var forma := RectangleShape2D.new()
	forma.size = Vector2(10, 6)
	consulta.shape = forma
	consulta.collision_mask = 1
	var limite := Rect2(Vector2.ZERO, calle.fondo.texture.get_size())
	var vistos := {}
	var pendientes: Array[Vector2i] = [Vector2i(calle.puertas[0].entrada() / 8.0)]
	while not pendientes.is_empty():
		var casilla: Vector2i = pendientes.pop_back()
		if casilla in vistos or not limite.has_point(Vector2(casilla) * 8.0):
			continue
		consulta.transform = Transform2D(0.0, Vector2(casilla) * 8.0 + Vector2(0, -3))
		if not espacio.intersect_shape(consulta, 1).is_empty():
			continue
		vistos[casilla] = true
		for direccion in Puerta.DIRECCIONES:
			pendientes.append(casilla + direccion)
	return vistos


func _cerca_de(punto: Vector2, libres: Dictionary) -> bool:
	return Vector2i(punto / 8.0) in libres or Vector2i((punto / 8.0).ceil()) in libres


func _probar_partida() -> void:
	partida = load("res://escenas/salas/partida.tscn").instantiate()
	partida.semilla = 7
	root.add_child(partida)
	await _esperar(5)
	pj = partida.jugador
	var inicio := partida.calle.casilla
	_comprobar(inicio.tipo == Mapa.Tipo.INICIO and partida.calle.enemigos().is_empty(), "se empieza sin enemigos")
	_comprobar(partida.calle.puertas.all(func(p: Puerta) -> bool:
		return p.estado == (Puerta.Estado.ABIERTA if p.direccion() in inicio.puertas else Puerta.Estado.TAPIADA)),
		"solo están abiertas las salidas que llevan a algo")

	var direccion := inicio.puertas[0]
	await _cruzar(direccion)
	var primera := partida.calle.casilla
	_comprobar(primera == partida.mapa.vecina(inicio, direccion), "andando por la puerta se llega a la calle de al lado")
	var puerta := partida.calle.puerta_hacia(-direccion)
	_comprobar(pj.position.distance_to(puerta.position) < 40.0, "y se aparece en la puerta contraria")
	_comprobar(partida.calle.enemigos().size() == primera.encuentro.primera.size(), "salen los enemigos de esa calle")
	_comprobar(puerta.estado == Puerta.Estado.CERRADA, "las salidas se cierran")
	pj._inmune = 99.0
	await _andar(-direccion, 60)
	_comprobar(partida.calle.casilla == primera, "y no dejan pasar")

	pj.vida.actual = 2
	await _despertar_a_todos()
	_comprobar(primera.limpia and puerta.estado == Puerta.Estado.ABIERTA, "al despertar a todos se abren")
	_comprobar(pj.vida.actual == 3, "y se recupera 1 de vida")

	await _cruzar(-direccion)
	_comprobar(partida.calle.casilla == inicio, "se puede volver atrás")
	await _cruzar(direccion)
	_comprobar(partida.calle.casilla == primera and partida.calle.enemigos().is_empty(), "una calle tranquila sigue tranquila")

	# Recorre el mapa entero andando, hasta vencer al jefe.
	# El jefe va al final, porque al vencerlo se acaba la partida.
	await _recorrer(primera, {inicio: true, primera: true, partida.mapa.jefe: true})
	await _recorrer(primera, {primera: true})
	var todas := partida.mapa.casillas.values().all(func(c: Mapa.Casilla) -> bool: return c.limpia)
	_comprobar(saltos == 0, "cada puerta lleva a la calle de al lado y a ninguna más")
	_comprobar(todas, "se puede recorrer el mapa entero y vencer al jefe")


## Entra en todas las que no estén en vistas. Si llega al jefe, lo vence y ya no sigue.
func _recorrer(casilla: Mapa.Casilla, vistas: Dictionary) -> bool:
	for direccion in casilla.puertas:
		var otra := partida.mapa.vecina(casilla, direccion)
		if otra in vistas:
			continue
		vistas[otra] = true
		await _cruzar(direccion)
		if partida.calle.casilla != otra:
			_comprobar(false, "no se llega de %s a %s" % [casilla.escena.resource_path, otra.escena.resource_path])
			return true
		pj._inmune = 99.0
		await _despertar_a_todos()
		if otra == partida.mapa.jefe or await _recorrer(otra, vistas):
			return true
		await _cruzar(-direccion)
	return false


# --- Ayudas ---

func _despertar_a_todos() -> void:
	for i in 10:
		await _esperar(40)
		if partida.calle.casilla.limpia:
			return
		for enemigo in partida.calle.enemigos():
			enemigo.vida.recibir(_golpe(), Vector2.RIGHT)
		await _esperar(30)


## Lo pone delante de la puerta y cruza andando.
func _cruzar(direccion: Vector2i) -> void:
	var destino := partida.mapa.vecina(partida.calle.casilla, direccion)
	pj.position = partida.calle.puerta_hacia(direccion).entrada()
	await _andar(direccion, 40)
	await _esperar(30)
	saltos += int(partida.calle.casilla != destino)


func _andar(direccion: Vector2i, fotogramas: int) -> void:
	var accion: String = {Vector2i.UP: "mover_arriba", Vector2i.DOWN: "mover_abajo",
		Vector2i.LEFT: "mover_izquierda", Vector2i.RIGHT: "mover_derecha"}[direccion]
	var antes := partida.calle
	Input.action_press(accion)
	for i in fotogramas:
		await physics_frame
		if partida.cambiando or partida.calle != antes:
			break
	Input.action_release(accion)


func _golpe() -> Golpe:
	var golpe := Golpe.new()
	golpe.dano = 99
	return golpe


func _esperar(fotogramas: int) -> void:
	for i in fotogramas:
		await physics_frame


func _comprobar(correcto: bool, texto: String) -> void:
	print("  bien   " if correcto else "  FALLO  ", texto)
	if not correcto:
		fallos += 1
