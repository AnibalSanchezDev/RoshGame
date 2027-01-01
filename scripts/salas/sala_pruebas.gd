extends Sala
## Sala para probar el movimiento, el combate y los poderes.


func _ready() -> void:
	super()
	limitar_camara(($Fondo as Sprite2D).texture.get_size())
	# Cada ayuda desaparece cuando ya se ha usado.
	jugador.ha_atacado.connect($Pruebas/Ayuda/Atacar.hide)
	jugador.ha_esquivado.connect($Pruebas/Ayuda/Esquivar.hide)
	jugador.carga.usado.connect(func(_indice: int) -> void: $Pruebas/Ayuda/Poderes.hide())
