## Class for global references
class_name GlobalsClass extends Node


const SCENE_MUSICS: Dictionary[String, String] = {
	"prologue": "Prologue BG Music (Potential) - MP3",
	"act_1": "Act I BG Music - MP3",
	"act_2": "Castle (Act II) - MP3",
	"epilogue_intro": "Epilogue (End) - MP3",
}


## Is the game in multiplayer?
var is_multiplayer: bool = false


func continue_to_next_act() -> void:
	var current := get_tree().current_scene.scene_file_path.get_basename().get_file()
	var next: String = SCENE_MUSICS.keys()[SCENE_MUSICS.keys().find(current) + 1]
	get_tree().change_scene_to_file("res://Scenes/%s.tscn" % next)
	SoundManager.play_music(SCENE_MUSICS[next])
