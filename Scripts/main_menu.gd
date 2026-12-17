extends Control


func start() -> void:
	SoundManager.play_music("Act I BG Music - MP3", 50, "REVERB")
	get_tree().change_scene_to_file("res://Scenes/prologue.tscn")


func credits() -> void:
	get_tree().change_scene_to_file("res://Scenes/Credits.tscn")


func settings() -> void:
	get_tree().change_scene_to_file("res://Scenes/Settings.tscn")
