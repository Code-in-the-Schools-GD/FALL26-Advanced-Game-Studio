extends TextureProgressBar

@onready var player:CharacterBody2D = $"../../Player"

func ready() -> void:
	min_value = 0
	value = player.health


func _process(_delta: float) -> void:
	max_value = player.max_health
	value =  player.health
