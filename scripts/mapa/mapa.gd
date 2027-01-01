class_name Mapa
extends RefCounted
## Mapa de una partida: casillas unidas por puertas, sacadas al azar de una zona.
## La misma semilla da siempre el mismo mapa.

enum Tipo { INICIO, CALLE, EVENTO, JEFE }


class Casilla:
	var sitio: Vector2i
	var tipo := Tipo.CALLE
	var escena: PackedScene
	var encuentro: Encuentro
	var evento: PackedScene
	## Las mejoras que ofrece su evento. Se sortean la primera vez que se mira.
	var oferta: Array[Mejora] = []
	var evento_hecho := false
	## Direcciones hacia las casillas con las que se une.
	var puertas: Array[Vector2i] = []
	## Cuántas puertas hay que cruzar desde el inicio.
	var distancia := 0
	var visitada := false
	var limpia := false


## Las casillas por su sitio. El inicio está en (0, 0).
var casillas: Dictionary[Vector2i, Casilla] = {}
var jefe: Casilla

var _azar := RandomNumberGenerator.new()


static func generar(zona: Zona, semilla: int) -> Mapa:
	var mapa := Mapa.new()
	mapa._azar.seed = semilla
	# Alguna forma puede no tener una calle que encaje: se prueba con otra.
	for intento in 100:
		mapa._trazar(zona.cuantas)
		mapa._repartir_eventos(zona)
		if mapa._repartir_calles(zona):
			mapa._repartir_encuentros(zona)
			return mapa
	push_error("No hay calles con las puertas necesarias en la zona " + zona.nombre)
	return null


func vecina(casilla: Casilla, direccion: Vector2i) -> Casilla:
	return casillas.get(casilla.sitio + direccion) if direccion in casilla.puertas else null


## Saca unas cuantas al azar, sin repetir.
func sortear(lista: Array, cuantas: int) -> Array:
	var quedan := lista.duplicate()
	var sacadas := []
	while not quedan.is_empty() and sacadas.size() < cuantas:
		sacadas.append(quedan.pop_at(_azar.randi_range(0, quedan.size() - 1)))
	return sacadas


func _trazar(cuantas: int) -> void:
	casillas.clear()
	_poner(Vector2i.ZERO).tipo = Tipo.INICIO
	while casillas.size() < cuantas - 1:
		var desde: Casilla = _elegir(casillas.values())
		var direccion: Vector2i = _elegir(Puerta.DIRECCIONES)
		var sitio := desde.sitio + direccion
		# Con pocas vecinas el mapa se ramifica en vez de hacerse un bloque.
		if sitio in casillas or _vecinas(sitio) > 1 or desde.puertas.size() > 2:
			continue
		_unir(desde, _poner(sitio))
	_medir()

	# El jefe cuelga de la casilla más lejana que tenga un hueco libre.
	var lejanas := casillas.values()
	lejanas.sort_custom(func(a: Casilla, b: Casilla) -> bool: return a.distancia > b.distancia)
	for casilla: Casilla in lejanas:
		var libres := Puerta.DIRECCIONES.filter(func(d: Vector2i) -> bool: return not casilla.sitio + d in casillas)
		if not libres.is_empty():
			jefe = _poner(casilla.sitio + _elegir(libres))
			jefe.tipo = Tipo.JEFE
			_unir(casilla, jefe)
			break
	_medir()


func _poner(sitio: Vector2i) -> Casilla:
	var casilla := Casilla.new()
	casilla.sitio = sitio
	casillas[sitio] = casilla
	return casilla


func _unir(a: Casilla, b: Casilla) -> void:
	a.puertas.append(b.sitio - a.sitio)
	b.puertas.append(a.sitio - b.sitio)


func _vecinas(sitio: Vector2i) -> int:
	var total := 0
	for direccion in Puerta.DIRECCIONES:
		if sitio + direccion in casillas:
			total += 1
	return total


func _medir() -> void:
	var pendientes: Array[Casilla] = [casillas[Vector2i.ZERO]]
	var vistas := {Vector2i.ZERO: true}
	while not pendientes.is_empty():
		var casilla: Casilla = pendientes.pop_front()
		for direccion in casilla.puertas:
			var otra := vecina(casilla, direccion)
			if not otra.sitio in vistas:
				vistas[otra.sitio] = true
				otra.distancia = casilla.distancia + 1
				pendientes.append(otra)


## Los eventos no salen junto al inicio, para que antes haya algo de pelea.
func _repartir_eventos(zona: Zona) -> void:
	var sitios := casillas.values().filter(func(c: Casilla) -> bool:
		return c.tipo == Tipo.CALLE and c.distancia > 1)
	var tipos := sortear(zona.eventos, zona.cuantos_eventos)
	for casilla: Casilla in sortear(sitios, zona.cuantos_eventos):
		casilla.tipo = Tipo.EVENTO
		casilla.evento = tipos.pop_back()


func _repartir_calles(zona: Zona) -> bool:
	var usadas := {}
	# Las que necesitan puertas más concretas eligen primero.
	var orden := casillas.values()
	orden.sort_custom(func(a: Casilla, b: Casilla) -> bool: return a.puertas.size() > b.puertas.size())
	for casilla: Casilla in orden:
		var opciones: Array[PackedScene] = zona.calles
		match casilla.tipo:
			Tipo.INICIO:
				opciones = [zona.inicio]
			Tipo.JEFE:
				opciones = [zona.final]
		opciones = opciones.filter(func(escena: PackedScene) -> bool: return _encaja(escena, casilla))
		if opciones.is_empty():
			return false
		var menos: int = opciones.map(func(escena: PackedScene) -> int: return usadas.get(escena, 0)).min()
		casilla.escena = _elegir(opciones.filter(
			func(escena: PackedScene) -> bool: return usadas.get(escena, 0) == menos))
		usadas[casilla.escena] = menos + 1
	return true


func _repartir_encuentros(zona: Zona) -> void:
	var ultimo: Encuentro = null
	for casilla: Casilla in casillas.values():
		if casilla.tipo != Tipo.CALLE:
			continue
		var dificultad := clampi(ceili(3.0 * casilla.distancia / maxi(jefe.distancia - 1, 1)), 1, 3)
		var opciones := zona.encuentros.filter(func(e: Encuentro) -> bool: return e.dificultad == dificultad)
		if opciones.size() > 1:
			opciones.erase(ultimo)
		casilla.encuentro = _elegir(opciones)
		ultimo = casilla.encuentro


func _encaja(escena: PackedScene, casilla: Casilla) -> bool:
	var tiene := puertas_de(escena)
	return casilla.puertas.all(func(d: Vector2i) -> bool: return d in tiene)


func _elegir(lista: Array) -> Variant:
	return lista[_azar.randi_range(0, lista.size() - 1)]


static var _puertas := {}

## Qué salidas tiene una calle, mirando sus puertas.
static func puertas_de(escena: PackedScene) -> Array:
	if not escena in _puertas:
		var calle := escena.instantiate()
		_puertas[escena] = calle.find_children("*", "Puerta").map(func(p: Puerta) -> Vector2i: return p.direccion())
		calle.free()
	return _puertas[escena]
