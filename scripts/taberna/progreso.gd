class_name Progreso
extends RefCounted
## Lo que se conserva entre partidas. Se guarda solo, en el archivo de guardado.

const VERSION := 1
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
## Cuántas veces se ha comprado cada mejora, por su id.
static var niveles := {}


static func _static_init() -> void:
	cargar()


static func cargar() -> void:
	monedas = 0
	victorias = 0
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
	for mejora in MEJORAS:
		niveles[mejora.id] = clampi(int(archivo.get_value("mejoras", mejora.id, 0)), 0, mejora.precios.size())


static func guardar() -> void:
	var archivo := ConfigFile.new()
	archivo.set_value("progreso", "version", VERSION)
	archivo.set_value("progreso", "monedas", monedas)
	archivo.set_value("progreso", "victorias", victorias)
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
	if victoria:
		victorias += 1
	guardar()
	return quedan


static func nivel(mejora: MejoraTaberna) -> int:
	return niveles.get(mejora.id, 0)


static func al_maximo(mejora: MejoraTaberna) -> bool:
	return nivel(mejora) >= mejora.precios.size()


static func precio(mejora: MejoraTaberna) -> int:
	return mejora.precios[nivel(mejora)]


static func comprar(mejora: MejoraTaberna) -> bool:
	if al_maximo(mejora) or monedas < precio(mejora):
		return false
	monedas -= precio(mejora)
	niveles[mejora.id] = nivel(mejora) + 1
	guardar()
	return true


static func aplicar(jugador: Jugador) -> void:
	for mejora in MEJORAS:
		mejora.aplicar(jugador, nivel(mejora))
