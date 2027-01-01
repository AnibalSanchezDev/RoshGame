extends SceneTree
## Prueba automática de los enemigos, el jefe y las rondas de la plaza.
## Uso: godot --headless --fixed-fps 60 --path . --script tests/prueba_enemigos.gd

const ESCENAS := "res://escenas/enemigos/%s.tscn"
const LEJOS := Vector2(60, 250)

var fallos := 0
var plaza: Plaza
var pj: Jugador


func _initialize() -> void:
	_probar()


func _probar() -> void:
	plaza = load("res://escenas/salas/plaza.tscn").instantiate()
	root.add_child(plaza)
	await _esperar(5)
	pj = plaza.jugador
	await _probar_danzante()
	await _probar_farolero()
	await _probar_tamborilera()
	await _probar_resaca()
	await _probar_vecinos()
	await _probar_onda()
	await _probar_jefe()
	await _probar_campo()
	await _probar_rondas()
	print("TODO CORRECTO" if fallos == 0 else "FALLOS: %d" % fallos)
	quit(mini(fallos, 1))


func _probar_danzante() -> void:
	await _vaciar(Vector2(200, 130))
	var danzante: Danzante = _sacar("danzante", Vector2(130, 130))
	_comprobar(not danzante.vida.recibir(_golpe(1), Vector2.LEFT), "recién aparecido no recibe golpes")
	await _hasta(func() -> bool: return danzante.estado == Danzante.Estado.AVISO, 120)
	_comprobar(danzante.sprite.animation == "reverencia", "el danzante avisa con una reverencia")
	_comprobar(pj.vida.actual == 5, "y no hace daño mientras avisa")
	await _hasta(func() -> bool: return pj.vida.actual < 5, 90)
	_comprobar(danzante.estado == Danzante.Estado.GIRO and pj.vida.actual == 4, "girando quita 1 de vida")

	# Contra la pared de la izquierda, sin nadie en medio.
	await _vaciar(Vector2(24, 180))
	danzante = _sacar("danzante", Vector2(90, 180))
	await _hasta(func() -> bool: return danzante.estado == Danzante.Estado.GIRO, 150)
	pj.position = Vector2(240, 270)
	await _hasta(func() -> bool: return danzante.estado == Danzante.Estado.ATURDIDO, 90)
	_comprobar(danzante.sprite.animation == "mareo", "si choca con la pared, se aturde")
	_comprobar(danzante.zona_golpe.esta_libre(), "aturdido no golpea")
	danzante.vida.recibir(_golpe(99), Vector2.RIGHT)
	_comprobar(danzante.despierto and danzante.sprite.animation == "despertar", "al vencerlo despierta")
	_comprobar(not danzante.zona_dano.is_in_group("objetivos"), "y nadie le apunta")
	await _esperar(90)
	_comprobar(danzante.sprite.animation == "despierto", "se queda despierto un momento")
	await _esperar(90)
	_comprobar(not is_instance_valid(danzante), "y se marcha")


func _probar_farolero() -> void:
	await _vaciar(Vector2(240, 130))
	var farolero: Farolero = _sacar("farolero", Vector2(130, 130))
	await _hasta(func() -> bool: return not _farolillos().is_empty(), 300)
	_comprobar(not _farolillos().is_empty(), "el farolero lanza un farolillo")
	_comprobar(pj.vida.actual == 5, "no hace daño en el aire")
	var farolillo: Farolillo = _farolillos()[0]
	_comprobar(farolillo.position.distance_to(pj.position) < 3.0, "cae donde estaba el jugador")
	await _esperar(70)
	_comprobar(pj.vida.actual == 4, "el fuego quema a quien se queda")
	farolero.queue_free()
	await _esperar(260)
	_comprobar(_farolillos().is_empty(), "el fuego se apaga solo")

	await _vaciar(Vector2(240, 130))
	farolero = _sacar("farolero", Vector2(200, 130))
	await _esperar(80)
	_comprobar(farolero.position.x < 185.0, "huye si te acercas")
	farolero.queue_free()


func _probar_tamborilera() -> void:
	await _vaciar(LEJOS)
	var danzante: Danzante = _sacar("danzante", Vector2(330, 130))
	var tamborilera: Tamborilera = _sacar("tamborilera", Vector2(350, 130))
	await _esperar(40)
	_comprobar(danzante.ritmo == tamborilera.multiplica, "dentro del anillo van más rápido")
	_comprobar(tamborilera.ritmo == 1.0, "ella no se acelera")
	_comprobar(tamborilera.anillo.visible, "el anillo se ve mientras toca")
	tamborilera.vida.recibir(_golpe(1), Vector2.RIGHT)
	await _esperar(2)
	_comprobar(danzante.ritmo == 1.0 and not tamborilera.anillo.visible, "al golpearla pierde el ritmo")
	await _esperar(120)
	_comprobar(tamborilera.toca(), "y luego vuelve a tocar")
	tamborilera.position = danzante.position + Vector2(90, 0)
	await _esperar(2)
	_comprobar(danzante.ritmo == 1.0, "fuera del anillo no acelera a nadie")


func _probar_resaca() -> void:
	await _vaciar(Vector2(200, 250))
	var danzante: Danzante = _sacar("danzante", Vector2(130, 130))
	var otro: Farolero = _sacar("farolero", Vector2(200, 130))
	await _esperar(35)
	danzante.vida.recibir(_golpe(0, [Mareo.ETIQUETA]), Vector2.ZERO)
	_comprobar(danzante.esta_mareado(), "Resaca marea al danzante")
	var antes := otro.vida.actual
	await _hasta(func() -> bool: return otro.vida.actual < antes, 200)
	_comprobar(otro.vida.actual < antes, "mareado golpea a otro enemigo")
	_comprobar(danzante.vida.actual == danzante.vida.maxima, "pero no a sí mismo")


func _probar_vecinos() -> void:
	await _vaciar(Vector2(160, 130))
	var danzante: Danzante = _sacar("danzante", Vector2(240, 120))
	await _esperar(35)
	pj.dios = load("res://datos/dioses/etilio.tres")
	pj.carga.energia = 100.0
	await _pulsar("poder_1")
	await _hasta(func() -> bool: return danzante.despierto, 300)
	_comprobar(danzante.despierto, "los vecinos de Verbena despiertan al danzante")
	for vecino in get_nodes_in_group("vecinos_aliados"):
		vecino.irse()


func _probar_onda() -> void:
	# Con el hueco delante no da; girada, sí.
	for caso: Array in [[0.0, 5, "por el hueco se pasa"], [PI / 2, 4, "fuera del hueco la onda golpea"]]:
		await _vaciar(Vector2(300, 130))
		var onda: Onda = load(ESCENAS % "onda").instantiate()
		onda.position = Vector2(200, 130)
		onda.golpe = _golpe(1)
		onda.giro = caso[0]
		plaza.add_child(onda)
		await _esperar(100)
		_comprobar(pj.vida.actual == caso[1], caso[2])
	await _esperar(180)
	_comprobar(plaza.find_children("*", "Onda", false, false).is_empty(), "la onda se acaba")


func _probar_jefe() -> void:
	await _vaciar(Vector2(240, 280))
	plaza._empezar(3)
	await _esperar(65)
	var jefe := plaza.jefe
	_comprobar(jefe != null and plaza.barra_jefe.visible, "el pregonero sale con su barra de vida")
	pj.vida.invulnerable = true
	var hace := {}
	for i in 600:
		pj._inmune = 1.0
		hace[jefe.sprite.animation] = true
		if not plaza.find_children("*", "Onda", false, false).is_empty():
			hace["onda"] = true
		await physics_frame
	_comprobar(hace.has("campana") and hace.has("onda"), "toca la campana y sale una onda")
	_comprobar(hace.has("preparar") and hace.has("embestida"), "avisa y embiste")
	_comprobar(not jefe.enfadado and plaza.campo.sentido == 0, "en la primera parte el campo no tira")

	jefe.vida.recibir(_golpe(23), Vector2.RIGHT)
	_comprobar(jefe.enfadado, "a media vida empieza la segunda parte")
	var sentidos := {}
	var danzantes := 0
	for i in 900:
		pj._inmune = 1.0
		sentidos[plaza.campo.sentido] = true
		danzantes = maxi(danzantes, plaza.enemigos().size() - 1)
		await physics_frame
	_comprobar(sentidos.has(1) and sentidos.has(-1), "el campo atrae y empuja")
	_comprobar(danzantes == 2, "acuden dos danzantes, no más")

	pj._inmune = 1.0
	jefe.vida.recibir(_golpe(99), Vector2.RIGHT)
	await _esperar(3)
	_comprobar(plaza.enemigos().is_empty(), "al vencerlo despiertan todos")
	_comprobar(not plaza.campo.activo and pj.corriente == Vector2.ZERO, "y el campo se apaga")
	await _esperar(240)
	_comprobar(is_instance_valid(jefe) and jefe.sprite.animation == "despierto", "el pregonero se queda en la plaza")
	_comprobar(plaza.ronda == 3, "y no empieza otra ronda")


func _probar_campo() -> void:
	await _vaciar(Vector2(330, 194))
	plaza.campo.tirar(true, 0.5)
	await _esperar(20)
	_comprobar(pj.position.x < 325.0, "atrae al jugador")
	await _esperar(20)
	var donde := pj.position
	await _esperar(10)
	_comprobar(pj.position == donde, "al acabar deja de tirar")
	plaza.campo.tirar(false, 0.5)
	await _esperar(20)
	_comprobar(pj.position.x > donde.x + 5.0, "empuja al jugador")
	await _vaciar(Vector2(262, 194))
	await _esperar(5)
	Input.action_press("mover_izquierda")
	await _esperar(20)
	Input.action_release("mover_izquierda")
	_comprobar(pj.vida.actual == 4, "tocarlo quema")


func _probar_rondas() -> void:
	plaza._empezar(0)
	await _esperar(70)
	_comprobar(plaza.enemigos().size() == 2, "la primera ronda trae dos danzantes")
	pj.vida.invulnerable = false
	pj._inmune = 0.0
	pj.vida.recibir(_golpe(99), Vector2.RIGHT)
	await _esperar(135)
	_comprobar(plaza.ronda == 0 and plaza.enemigos().size() == 2 and pj.vida.actual == 5, "si caes, repites la ronda")
	for numero in 3:
		await _esperar(35)
		for enemigo in plaza.enemigos():
			enemigo.vida.recibir(_golpe(99), Vector2.RIGHT)
		pj._inmune = 9.0
		await _esperar(175)
	_comprobar(plaza.ronda == 3 and plaza.jefe != null, "tras tres rondas sale el pregonero")


# --- Ayudas ---

## Quita las rondas y los ataques, y deja al jugador entero en ese punto.
func _vaciar(punto: Vector2) -> void:
	plaza._vuelta += 1
	plaza._limpiar()
	await _esperar(75)
	pj.revivir(punto)
	pj._inmune = 0.0
	await _esperar(2)


func _sacar(nombre: String, sitio: Vector2) -> Enemigo:
	var nuevo: Enemigo = load(ESCENAS % nombre).instantiate()
	nuevo.position = sitio
	plaza.add_child(nuevo)
	return nuevo


func _farolillos() -> Array[Node]:
	return plaza.find_children("*", "Farolillo", false, false)


func _golpe(dano: int, etiquetas: Array[StringName] = []) -> Golpe:
	var golpe := Golpe.new()
	golpe.dano = dano
	golpe.etiquetas = etiquetas
	return golpe


func _hasta(condicion: Callable, maximo: int) -> void:
	for i in maximo:
		if condicion.call():
			return
		await physics_frame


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
