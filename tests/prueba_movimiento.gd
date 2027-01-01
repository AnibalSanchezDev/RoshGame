extends SceneTree
## Prueba automática: abre la sala y comprueba movimiento, paredes y cámara.
## Uso: godot --headless --path . --script tests/prueba_movimiento.gd

var fallos := 0


func _initialize() -> void:
	_probar()


func _probar() -> void:
	var sala: Node = load("res://escenas/sala.tscn").instantiate()
	root.add_child(sala)
	var pj: CharacterBody2D = sala.get_node("Personaje")
	var sprite: AnimatedSprite2D = pj.get_node("Sprite")
	var inicio := pj.position
	await _esperar(5)
	_comprobar(pj.position == inicio, "sin pulsar nada, no se mueve")

	for caso: Array in [
		["mover_derecha", Vector2.RIGHT, "andar_lado"],
		["mover_izquierda", Vector2.LEFT, "andar_lado"],
		["mover_abajo", Vector2.DOWN, "andar_abajo"],
		["mover_arriba", Vector2.UP, "andar_arriba"],
	]:
		pj.position = inicio
		await _mover([caso[0]], 30)
		var avance := pj.position - inicio
		_comprobar(avance.normalized().is_equal_approx(caso[1]) and avance.length() > 30.0,
			"%s mueve en su dirección" % caso[0])
		_comprobar(sprite.animation == caso[2], "%s usa %s" % [caso[0], caso[2]])
		_comprobar(sprite.flip_h == (caso[0] == "mover_izquierda"), "%s mira al lado correcto" % caso[0])

	pj.position = inicio
	await _mover(["mover_derecha", "mover_abajo"], 10)
	_comprobar(pj.velocity.length() <= pj.velocidad + 0.1, "en diagonal no corre más")
	await _esperar(3)
	_comprobar(pj.velocity == Vector2.ZERO, "al soltar, se para")

	# Empujar 10 segundos contra cada esquina no debe sacarlo de la sala.
	var paredes: TileMapLayer = sala.get_node("Paredes")
	var zona := Rect2(paredes.get_used_rect().grow(-1))
	zona = Rect2(zona.position * 16.0, zona.size * 16.0)
	for teclas: Array in [["mover_derecha", "mover_abajo"], ["mover_izquierda", "mover_arriba"]]:
		pj.position = inicio
		await _mover(teclas, 600)
		_comprobar(zona.has_point(pj.position), "las paredes lo frenan con %s" % [teclas])
		_comprobar(pj.position.distance_to(inicio) > 50.0, "ha recorrido la sala con %s" % [teclas])

	var camara: Camera2D = pj.get_node("Camara")
	_comprobar(camara.limit_right == 46 * 16 and camara.limit_bottom == 30 * 16, "la cámara acaba donde la sala")

	print("TODO CORRECTO" if fallos == 0 else "FALLOS: %d" % fallos)
	quit(mini(fallos, 1))


func _mover(acciones: Array, fotogramas: int) -> void:
	for a: String in acciones:
		Input.action_press(a)
	await _esperar(fotogramas)
	for a: String in acciones:
		Input.action_release(a)


func _esperar(fotogramas: int) -> void:
	for i in fotogramas:
		await physics_frame


func _comprobar(correcto: bool, texto: String) -> void:
	print("  bien   " if correcto else "  FALLO  ", texto)
	if not correcto:
		fallos += 1
