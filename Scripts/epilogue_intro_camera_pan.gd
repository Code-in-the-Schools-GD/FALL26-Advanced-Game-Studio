extends Camera2D


@export var player: Node2D
var time: float = 0.0
var end_pos: Vector2 = Vector2(710, -300)
var player_end_pos_x: float = 150.0
var ripple: PackedScene = preload("res://Scenes/ripple.tscn")
var is_ripley_scott: bool = false
var ripple_count: int = 0



func _physics_process(delta: float) -> void:
	if time > 16.8 + 1.5 and not is_ripley_scott:
		position = lerp(position, end_pos, (time - 16.8 -1.5) / 5.0)
		player.position.x = lerp(player.position.x, player_end_pos_x, (time - 16.8 - 1.5) / 5.0)
	if time > 0.04 and is_ripley_scott and ripple_count < 90:
		var instance = ripple.instantiate()
		instance.position = Vector2(randf()*1720, randf()*800)
		position = EpilogueIntroAnimation.get_random_camera_pos() + end_pos
		add_child(instance)
		time = 0.0
		ripple_count += 1
	if time > 16.8 + 1.5+3.0: 
		time = 0.0
		is_ripley_scott = true
	time += delta
