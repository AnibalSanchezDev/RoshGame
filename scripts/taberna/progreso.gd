class_name Progreso
extends RefCounted
## Lo que se conserva entre partidas. Se guarda solo, en el archivo de guardado.

## Por dónde va el tutorial.
enum Tutorial { PELEAR, JURAR, PODERES, COMPRAR, SALIR, HECHO }

const VERSION := 1
## Lo que da la tabernera en el tutorial, una sola vez.
const REGALO := 15
## Parte de las monedas ganadas que se conserva.
const AL_VOLVER := 0.75
const AL_CAER := 0.33
const MEJORAS: Array[MejoraTaberna] = [
	preload("res://datos/taberna/punteria.tres"),
	preload("res://datos/taberna/aguante.tres"),
	preload("res://datos/taberna/ligereza.tres"),
]

static var ruta := "user://progreso.cfg"
static var monedas := 0
static var victorias := 0
## Partidas acabadas, ganando o cayendo.
static var partidas := 0
static var tutorial := Tutorial.PELEAR
static var regalo_dado := false
## Cuántas veces se ha comprado cada mejora, por su id.
static var niveles := {}


static func _static_init() -> void:
	cargar()


static func cargar() -> void:
	monedas = 0
	victorias = 0
	partidas = 0
	tutorial = Tutorial.PELEAR
	regalo_dado = false
	niveles = {}
	var archivo := ConfigFile.new()
	var fallo := archivo.load(ruta)
	if fallo == ERR_FILE_NOT_FOUND:
		return
	if fallo != OK:
		# No se pisa un archivo que no se entiende: se aparta y se empieza de cero.
		push_warning("No se puede leer el guardado. Se aparta en " + ruta + ".roto")
		DirAccess.rename_absolute(ruta, ruta + ".roto")
		return
	monedas = maxi(int(archivo.get_value("progreso", "monedas", 0)), 0)
	victorias = maxi(int(archivo.get_value("progreso", "victorias", 0)), 0)
	partidas = maxi(int(archivo.get_value("progreso", "partidas", 0)), 0)
	tutorial = clampi(int(archivo.get_value("progreso", "tutorial", 0)), 0, Tutorial.HECHO) as Tutorial
	regalo_dado = bool(archivo.get_value("progreso", "regalo_dado", false))
	for mejora in MEJORAS:
		niveles[mejora.id] = clampi(int(archivo.get_value("mejoras", mejora.id, 0)), 0, mejora.precios.size())


static func guardar() -> void:
	var archivo := ConfigFile.new()
	archivo.set_value("progreso", "version", VERSION)
	archivo.set_value("progreso", "monedas", monedas)
	archivo.set_value("progreso", "victorias", victorias)
	archivo.set_value("progreso", "partidas", partidas)
	archivo.set_value("progreso", "tutorial", tutorial)
	archivo.set_value("progreso", "regalo_dado", regalo_dado)
	for id: String in niveles:
		archivo.set_value("mejoras", id, niveles[id])
	# Primero en otro archivo: si se corta la luz a medias, el bueno sigue entero.
	var nuevo := ruta + ".nuevo"
	if archivo.save(nuevo) != OK or DirAccess.rename_absolute(nuevo, ruta) != OK:
		push_error("No se ha podido guardar en " + ruta)


## Suma la parte de lo ganado que toca y guarda. Devuelve cuántas se quedan.
static func cobrar(ganadas: int, victoria: bool) -> int:
	var quedan := roundi(ganadas * (AL_VOLVER if victoria else AL_CAER))
	monedas += quedan
	partidas += 1
	if victoria:
		victorias += 1
	guardar()
	return quedan


static func avanzar_tutorial(hasta: Tutorial) -> void:
	tutorial = hasta
	if tutorial == Tutorial.COMPRAR:
		if not regalo_dado:
			regalo_dado = true
			monedas += REGALO
		if not MEJORAS.any(se_puede_comprar):
			tutorial = Tutorial.SALIR
	guardar()


static func se_puede_comprar(mejora: MejoraTaberna) -> bool:
	return not al_maximo(mejora) and monedas >= precio(mejora)


static func nivel(mejora: MejoraTaberna) -> int:
	return niveles.get(mejora.id, 0)


static func al_maximo(mejora: MejoraTaberna) -> bool:
	return nivel(mejora) >= mejora.precios.size()


static func precio(mejora: MejoraTaberna) -> int:
	return mejora.precios[nivel(mejora)]


static func comprar(mejora: MejoraTaberna) -> bool:
	if not se_puede_comprar(mejora):
		return false
	monedas -= precio(mejora)
	niveles[mejora.id] = nivel(mejora) + 1
	guardar()
	return true


static func aplicar(jugador: Jugador) -> void:
	for mejora in MEJORAS:
		mejora.aplicar(jugador, nivel(mejora))
