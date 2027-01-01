extends Node
## Lo primero que se abre. La primera vez lleva al tutorial y las demás, a la taberna.

@export_file("*.tscn") var tutorial: String
@export_file("*.tscn") var taberna: String


func _ready() -> void:
	var empieza := Progreso.tutorial == Progreso.Tutorial.PELEAR
	get_tree().change_scene_to_file.call_deferred(tutorial if empieza else taberna)
