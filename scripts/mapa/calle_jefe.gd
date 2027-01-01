class_name CalleJefe
extends Calle
## La plaza del pregonero: el jefe, su campo rojo y los danzantes que acuden.

@export var escena_jefe: PackedScene
@export var ayudante: PackedScene
@export var ayudantes := 2

@onready var campo: CampoRojo = $CampoRojo

var jefe: Pregonero


func _ready() -> void:
	super()
	if casilla.limpia:
		campo.apagar()


func _empezar() -> void:
	_poner_puertas(Puerta.Estado.CERRADA)
	jefe = sacar(escena_jefe, ($Enemigos.get_child(0) as Marker2D).position)
	jefe.campo = campo
	jefe.pide_ayuda.connect(_mandar_ayuda)
	jefe.segunda_parte.connect(func() -> void: aviso.emit("¡El campo despierta!", 1.6))
	# Espera a que la partida esté escuchando.
	(func() -> void: jefe_presentado.emit(jefe)).call_deferred()


func _mandar_ayuda() -> void:
	var sitios := _sitios_lejanos()
	for i in maxi(ayudantes - (enemigos().size() - 1), 0):
		# Sin monedas: si no, convendría alargar la pelea.
		sacar(ayudante, sitios[i]).monedas = 0


func _al_despertar(quien: Enemigo) -> void:
	# Con el jefe despiertan todos. Sin él, los ayudantes no cuentan.
	if quien != jefe:
		return
	for otro in enemigos():
		otro.despertar()
	aviso.emit("«¡Espera! ¡Yo sé cómo te llamas!»", 5.0)
	_terminar()
