class_name MejoraTaberna
extends Resource
## Una mejora pequeña y para siempre que vende la tabernera.

enum Que { GOLPE_DOBLE, VIDA, VELOCIDAD }

## Con este nombre se guarda. No lo cambies si ya hay partidas guardadas.
@export var id := ""
@export var nombre := ""
@export_multiline var descripcion := ""
@export var icono: Texture2D
@export var que := Que.VIDA
## Cuánto suma cada nivel: gotas de vida, o una parte de 1 en las otras dos.
@export var por_nivel := 1.0
## Lo que cuesta cada nivel. Hay tantos niveles como precios.
@export var precios: Array[int] = []


func aplicar(jugador: Jugador, nivel: int) -> void:
	match que:
		Que.GOLPE_DOBLE:
			jugador.golpe_doble = por_nivel * nivel
		Que.VIDA:
			jugador.vida.ampliar(int(por_nivel) * nivel)
		Que.VELOCIDAD:
			jugador.velocidad *= 1.0 + por_nivel * nivel
