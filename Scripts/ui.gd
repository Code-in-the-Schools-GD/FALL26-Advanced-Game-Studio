class_name UI extends CanvasLayer


func fade(out: bool = true, completion_frames: int = 60):
	$Control/ColorRect.self_modulate.a = 0.0 if out else 1.0
	
	for i in range(completion_frames):
		$Control/ColorRect.self_modulate.a += 1.0 / completion_frames * (1 if out else -1)
		await Globals.get_tree().process_frame
	
	$Control/ColorRect.self_modulate.a = 1.0 if out else 0.0


func _process(_delta: float) -> void:
	if get_player().arena == null:
		$HUD/WaveNum.text = ""
	else:
		$HUD/WaveNum.text = "Wave " + str(get_player().arena.current_wave + 1)


func get_player() -> Player:
	return get_parent()
