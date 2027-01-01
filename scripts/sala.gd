extends Node2D
## Sala de pruebas. Hace que la cámara no enseñe lo que hay fuera de las paredes.

@onready var paredes: TileMapLayer = $Paredes
@onready var camara: Camera2D = $Personaje/Camara


func _ready() -> void:
	var zona := paredes.get_used_rect()
	var baldosa := paredes.tile_set.tile_size
	camara.limit_left = zona.position.x * baldosa.x
	camara.limit_top = zona.position.y * baldosa.y
	camara.limit_right = zona.end.x * baldosa.x
	camara.limit_bottom = zona.end.y * baldosa.y
