extends SceneTree
## Prueba automática de la taberna: jurar, comprar, ganar monedas y guardar.
## Uso: godot --headless --fixed-fps 60 --path . --script tests/prueba_taberna.gd

const RUTA := "user://progreso_de_prueba.cfg"
const TABERNA := "res://escenas/salas/taberna.tscn"

var fallos := 0
var pj: Jugador


func _initialize() -> void:
	# Otro archivo, para no tocar la partida guardada de verdad.
	Progreso.ruta = RUTA
	_borrar()
	Progreso.cargar()
	_probar()


func _probar() -> void:
	_probar_guardado()
	await _probar_taberna()
	await _probar_mejoras()
	await _probar_caida()
	await _probar_victoria()
	_borrar()
	print("TODO CORRECTO" if fallos == 0 else "FALLOS: %d" % fallos)
	quit(mini(fallos, 1))


func _probar_guardado() -> void:
	_comprobar(Progreso.monedas == 0, "sin archivo se empieza de cero")
	Progreso.monedas = 100
	var aguante := Progreso.MEJORAS[1]
	_comprobar(Progreso.comprar(aguante) and Progreso.monedas == 70, "comprar resta lo que cuesta")
	Progreso.monedas = 0
	Progreso.cargar()
	_comprobar(Progreso.monedas == 70 and Progreso.nivel(aguante) == 1, "lo comprado y las monedas siguen al volver a abrir")
	_comprobar(not Progreso.comprar(aguante) and Progreso.monedas == 70, "sin monedas bastantes no se compra")
	Progreso.monedas = 500
	Progreso.comprar(aguante)
	_comprobar(Progreso.al_maximo(aguante) and not Progreso.comprar(aguante) and Progreso.monedas == 420, "cada mejora tiene un tope")
	_comprobar(not FileAccess.file_exists(RUTA + ".nuevo"), "no deja archivos a medias")

	var archivo := FileAccess.open(RUTA, FileAccess.WRITE)
	archivo.store_string("[progreso\nesto no = = vale")
	archivo.close()
	Progreso.cargar()
	_comprobar(Progreso.monedas == 0 and FileAccess.file_exists(RUTA + ".roto"), "un archivo estropeado se aparta y no se pierde")

	archivo = FileAccess.open(RUTA, FileAccess.WRITE)
	archivo.store_string("[progreso]\nmonedas=-5\n[mejoras]\naguante=99\n")
	archivo.close()
	Progreso.cargar()
	_comprobar(Progreso.monedas == 0 and Progreso.nivel(aguante) == 2, "los valores imposibles se corrigen")
	_borrar()
	Progreso.cargar()


func _probar_taberna() -> void:
	Progreso.tutorial = Progreso.Tutorial.HECHO
	change_scene_to_file(TABERNA)
	await _esperar(5)
	var taberna := current_scene as Taberna
	pj = taberna.jugador
	_comprobar(pj.dios == null and not taberna.get_node("Interfaz/Poder1").visible, "se entra sin dios ni poderes")
	await _pulsar("atacar")
	_comprobar(pj.estado == Jugador.Estado.LIBRE, "en la taberna no se pelea")

	await _ir_a(Vector2(400, 66))
	await _pulsar("atacar")
	_comprobar(current_scene == taberna and taberna.dicho.text == Taberna.SIN_DIOS, "sin jurar no se sale")

	for parroquiano: Parroquiano in [taberna.tabernera] + taberna.clientes:
		await _ir_a(parroquiano.atencion.global_position + Vector2(0, 14))
		_comprobar(parroquiano.atencion.cartel.visible and parroquiano.sprite.animation == &"hablar", "%s habla al acercarse" % parroquiano.name)

	var posfacio: Parroquiano = taberna.clientes[1]
	await _pulsar("atacar")
	await _esperar(15)
	_comprobar(taberna.panel.visible and paused, "se ve lo que da el dios")
	await _pulsar("esquivar")
	_comprobar(not taberna.panel.visible and pj.dios == null, "se puede salir sin jurar")
	await _jurar()
	_comprobar(pj.dios == posfacio.dios and posfacio.jurado and posfacio.sprite.animation == &"elegido", "jurar da su arma y sus poderes")
	await _ir_a(taberna.clientes[0].atencion.global_position + Vector2(0, 14))
	await _jurar()
	_comprobar(pj.dios == taberna.clientes[0].dios and not posfacio.jurado, "se puede cambiar de idea")

	Progreso.monedas = 32
	await _ir_a(taberna.tabernera.atencion.global_position + Vector2(0, 14))
	await _pulsar("atacar")
	await _esperar(15)
	await _pulsar("mover_derecha")
	await _pulsar("atacar")
	await _esperar(15)
	_comprobar(pj.vida.maxima == 6 and pj.vida.actual == 6 and Progreso.monedas == 2, "la tabernera vende una gota de vida")
	_comprobar(taberna.get_node("Interfaz/Vida").get_child_count() == 6 and taberna.get_node("Interfaz/Monedas/Cuantas").text == "2", "y se ve al momento")
	_comprobar(taberna.panel.visible, "la tienda sigue abierta")
	await _pulsar("atacar")
	await _esperar(5)
	_comprobar(not taberna.panel.visible and pj.vida.maxima == 6, "sin monedas no vende")

	await _ir_a(Vector2(400, 66))
	await _pulsar("atacar")
	await _esperar(5)
	_comprobar(current_scene is Partida, "con dios se sale a las calles")
	pj = (current_scene as Partida).jugador
	_comprobar(pj.dios.nombre == "Etilio" and pj.vida.maxima == 6, "con lo jurado y lo comprado")


func _probar_mejoras() -> void:
	var normal: float = load("res://escenas/jugador/jugador.tscn").instantiate().velocidad
	Progreso.niveles["ligereza"] = 3
	Progreso.aplicar(pj)
	_comprobar(is_equal_approx(pj.velocidad, normal * 1.12), "ligereza sube un 12 % como mucho")
	pj.velocidad = normal
	Progreso.niveles.erase("ligereza")
	pj.golpe_doble = 1.0
	await _pulsar("atacar")
	_comprobar(pj._ataque.accion.golpe.dano == 2 * pj.arma.ataques[0].accion.golpe.dano, "puntería hace el doble de daño")
	pj.golpe_doble = 0.0
	await _esperar(40)

	# El tope de vecinos del báculo cuenta también a los de un golpe doble.
	pj.dios = Sala.DIOSES[1]
	pj.carga.energia = 100.0
	for i in 5:
		pj.golpe_doble = float(i % 2)
		pj.carga.energia = 100.0
		await _pulsar("atacar")
		await _esperar(35)
	var vivos := get_nodes_in_group("vecinos_aliados").filter(func(v: Vecino) -> bool: return not v.se_va)
	_comprobar(vivos.size() == 3, "con golpes dobles no salen más vecinos de la cuenta (%d)" % vivos.size())
	pj.golpe_doble = 0.0


func _probar_caida() -> void:
	var partida := current_scene as Partida
	partida.monedas = 10
	var danzante := partida.calle.sacar(load("res://escenas/enemigos/danzante.tscn"), pj.position + Vector2(40, 0))
	await _esperar(60)
	danzante.vida.invulnerable = false
	danzante.vida.recibir(_golpe(), Vector2.RIGHT)
	await _esperar(5)
	_comprobar(partida.calle.find_children("*", "Moneda", true, false).size() == 2, "al despertar suelta monedas")
	await _esperar(150)
	_comprobar(partida.monedas == 12, "que van solas al jugador")

	var antes := Progreso.monedas
	pj._inmune = 0.0
	pj.vida.invulnerable = false
	pj.vida.recibir(_golpe(), Vector2.RIGHT)
	await _esperar(80)
	_comprobar(partida.resumen.visible and partida.resumen.quedan.text == "Te quedas con 4", "al caer se conserva un tercio")
	Progreso.cargar()
	_comprobar(Progreso.monedas == antes + 4, "ya está guardado aunque se cierre el juego")
	await _esperar(35)
	await _pulsar("atacar")
	await _esperar(5)
	_comprobar(current_scene is Taberna and not paused, "y se vuelve a la taberna")
	pj = (current_scene as Taberna).jugador
	_comprobar(pj.dios == null and pj.vida.actual == 6, "a elegir dios otra vez, con toda la vida")


func _probar_victoria() -> void:
	Sala.dios_elegido = Sala.DIOSES[0]
	change_scene_to_file("res://escenas/salas/partida.tscn")
	await _esperar(5)
	var partida := current_scene as Partida
	pj = partida.jugador
	partida._cambiar(partida.mapa.jefe, partida.mapa.jefe.puertas[0])
	await _esperar(60)
	pj._inmune = 99.0
	var jefe := (partida.calle as CalleJefe).jefe
	jefe.vida.invulnerable = false
	jefe.vida.recibir(_golpe(), Vector2.RIGHT)
	await _esperar(120)
	_comprobar(partida.monedas == jefe_monedas(), "el pregonero suelta muchas monedas (%d)" % partida.monedas)
	await _esperar(260)
	_comprobar(partida.resumen.visible and partida.resumen.quedan.text == "Te quedas con %d" % roundi(jefe_monedas() * 0.75), "al ganar se conservan tres cuartos")
	_comprobar(Progreso.victorias == 1, "y se apunta la victoria")
	await _esperar(35)
	await _pulsar("atacar")
	await _esperar(5)
	_comprobar(current_scene is Taberna, "después del jefe se vuelve a la taberna")


# --- Ayudas ---

func jefe_monedas() -> int:
	return load("res://escenas/enemigos/pregonero.tscn").instantiate().monedas


func _jurar() -> void:
	# Tras cerrar un menú, los botones tardan un momento en volver a valer.
	await _esperar(12)
	await _pulsar("atacar")
	await _esperar(15)
	await _pulsar("atacar")
	await _esperar(3)


func _ir_a(punto: Vector2) -> void:
	pj.position = punto
	await _esperar(5)


func _pulsar(accion: String) -> void:
	Input.action_press(accion)
	await _esperar(3)
	Input.action_release(accion)
	await _esperar(3)


func _borrar() -> void:
	for final: String in ["", ".nuevo", ".roto"]:
		if FileAccess.file_exists(RUTA + final):
			DirAccess.remove_absolute(RUTA + final)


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
