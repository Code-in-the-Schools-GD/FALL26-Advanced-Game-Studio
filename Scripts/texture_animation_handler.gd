extends Node


@export var output: Sprite2D

var time: float = 0.0
var timer: float = 0.0
var counter: int = 0
var epilogue := preload("res://Scenes/Epilogue.tscn")


func _physics_process(delta: float) -> void:
	if counter == 239 and time >= 25.0:
		counter = 0
	if time < 25.0 and timer > 0.08 and counter < 239:
		ResourceLoader.load_threaded_request("res://Sprites/Stages/Epilogue/output/%d.png" % (counter + 1))
		counter += 1
		timer = 0.0
	else:
		if time > 25.0:
			if time <= 29.0:
				output.texture = ResourceLoader.load_threaded_get("res://Sprites/Stages/Epilogue/output/%d.png" % (counter + 1))
				counter += 1
			else:
				get_tree().change_scene_to_packed(epilogue)
	time += delta
	timer += delta
