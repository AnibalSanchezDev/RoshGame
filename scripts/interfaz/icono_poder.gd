class_name IconoPoder
extends Control
## Icono de un poder. Se tapa mientras se recarga y se apaga si falta energía.

const FONDO := Color("161a34")
const BORDE_LISTO := Color("6fd6cf")
const BORDE_ESPERA := Color("515e88")
const AVISO := Color("e4e9f4")

@export var indice := 0

var carga: CargaPoderes
var _aviso := 0.0


func avisar() -> void:
	_aviso = 0.25


func _process(delta: float) -> void:
	_aviso = maxf(_aviso - delta, 0.0)
	queue_redraw()


func _draw() -> void:
	if carga == null or indice >= carga.poderes.size():
		return
	var poder := carga.poderes[indice]
	var listo := carga.listo(indice)
	draw_rect(Rect2(0, 0, 20, 20), AVISO if _aviso > 0.0 else BORDE_LISTO if listo else BORDE_ESPERA)
	draw_rect(Rect2(1, 1, 18, 18), FONDO)
	var tono := Color.WHITE if carga.tiene_energia(indice) else Color(0.45, 0.45, 0.55)
	draw_texture(poder.icono, Vector2(2, 2), tono)
	var falta := ceilf(carga.esperas[indice] / poder.recarga * 18.0)
	draw_rect(Rect2(1, 19.0 - falta, 18, falta), Color(FONDO, 0.8))
