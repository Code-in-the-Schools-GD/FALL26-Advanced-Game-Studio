extends Control



func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("escape"):
		change_pause()


func change_pause() -> void:
	get_tree().paused = not get_tree().paused
	visible = get_tree().paused
	if get_tree().paused:
		for i: AudioStreamPlayer in SoundManager.get_children().filter(func a(e): return e is AudioStreamPlayer):
			if i.is_in_group("Music"):
				i.volume_linear *= 0.5
			elif i.is_in_group("SFX"):
				i.stream_paused = true
	else:
		for i: AudioStreamPlayer in SoundManager.get_children().filter(func a(e): return e is AudioStreamPlayer):
			if i.is_in_group("Music"):
				i.volume_linear *= 2
			elif i.is_in_group("SFX"):
				i.stream_paused = false


func quit() -> void:
	get_tree().quit()
