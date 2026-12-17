## Class for global references
class_name GlobalsClass extends Node


const SCENE_ORDER: Array[String] = [
	"prologue",
	"act_1",
	"act_2",
	"epilogue_intro"
]


## Is the game in multiplayer?
var is_multiplayer: bool = false


func continue_to_next_act() -> void:
	var current := get_tree().current_scene.scene_file_path.get_basename().get_file()
	get_tree().change_scene_to_file("res://Scenes/%s.tscn" % SCENE_ORDER[SCENE_ORDER.find(current) + 1])
