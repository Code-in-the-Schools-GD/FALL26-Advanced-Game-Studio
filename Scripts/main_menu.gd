extends Control


func _ready() -> void:
	SoundManager.play_music("Title_Beginning BG Music", 50, "REVERB")


func start() -> void:
	SoundManager.play_music(GlobalsClass.SCENE_MUSICS["prologue"], 50)
	get_tree().change_scene_to_file("res://Scenes/prologue.tscn")


func credits() -> void:
	get_tree().change_scene_to_file("res://Scenes/Credits.tscn")


func settings() -> void:
	get_tree().change_scene_to_file("res://Scenes/Settings.tscn")


func quit() -> void:
	get_tree().quit()
