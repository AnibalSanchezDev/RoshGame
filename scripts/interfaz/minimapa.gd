class_name Minimapa
extends Control
## Mapa pequeño de la partida. Enseña las calles visitadas y las que se ven desde ellas.

const CASILLA := Vector2(9, 7)
const HUECO := Vector2(3, 3)
const FONDO := Color("0f0e22")
const VISITADA := Color("7888b4")
const VISTA := Color("3f4a78")
const ACTUAL := Color("ffe2a0")
const JEFE := Color("fa1846")
const EVENTO := Color("6fd6cf")

var mapa: Mapa:
	set(valor):
		mapa = valor
		queue_redraw()
var actual: Mapa.Casilla:
	set(valor):
		actual = valor
		queue_redraw()


func _draw() -> void:
	if mapa == null:
		return
	var vistas: Array[Mapa.Casilla] = []
	for casilla: Mapa.Casilla in mapa.casillas.values():
		if casilla.visitada or casilla.puertas.any(
				func(d: Vector2i) -> bool: return mapa.vecina(casilla, d).visitada):
			vistas.append(casilla)
	var desde := Vector2i.MAX
	var hasta := Vector2i.MIN
	for casilla in vistas:
		desde = desde.min(casilla.sitio)
		hasta = hasta.max(casilla.sitio)
	# Pegado a la esquina de arriba a la derecha.
	var paso := CASILLA + HUECO
	var origen := Vector2(size.x, 0) - Vector2(hasta.x + 1, desde.y) * paso + Vector2(HUECO.x, 0)
	for casilla in vistas:
		var sitio := origen + Vector2(casilla.sitio) * paso
		for direccion in casilla.puertas:
			if casilla.visitada:
				var centro := sitio + CASILLA / 2.0
				draw_rect(Rect2((centro + Vector2(direccion) * paso / 2.0 - Vector2(1.5, 1.5)).floor(), Vector2(3, 3)), FONDO)
				draw_rect(Rect2((centro + Vector2(direccion) * paso / 2.0 - Vector2(0.5, 0.5)).floor(), Vector2(1, 1)), VISITADA)
		draw_rect(Rect2(sitio - Vector2.ONE, CASILLA + Vector2(2, 2)), FONDO)
		var color := VISITADA if casilla.visitada else VISTA
		if casilla == actual:
			color = ACTUAL
		draw_rect(Rect2(sitio, CASILLA), color)
		if casilla.tipo == Mapa.Tipo.JEFE:
			draw_rect(Rect2(sitio + Vector2(3, 2), Vector2(3, 3)), JEFE)
		elif casilla.tipo == Mapa.Tipo.EVENTO and not casilla.evento_hecho:
			draw_rect(Rect2(sitio + Vector2(3, 2), Vector2(3, 3)), FONDO if casilla == actual else EVENTO)
