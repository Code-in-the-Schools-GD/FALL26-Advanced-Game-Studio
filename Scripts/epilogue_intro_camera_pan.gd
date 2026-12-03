extends Camera2D
@export var player : Node2D
var time : float = 0.0
var endpos : Vector2 = Vector2(710, -300)
var playerendposx : float = 150.0
var ripple : PackedScene = preload("res://Scenes/ripple.tscn")
var isripleyscott : bool = false
var ripplecount : int = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.



func _physics_process(delta: float) -> void:
	if time > 16.8 + 1.5 and not isripleyscott:
		position = lerp(position, endpos, (time - 16.8 -1.5)/5.0 )
		player.position.x = lerp(player.position.x, playerendposx, (time - 16.8 - 1.5)/5.0)
	if time > 0.04 and isripleyscott and ripplecount < 40:
		var instance = ripple.instantiate()
		instance.global_position = Vector2(100+randf()*1720, randf()*300-200)
		add_child(instance)
		time = 0.0
		ripplecount += 1
	if time > 16.8 + 1.5+3.0: 
		time = 0.0
		isripleyscott = true
	time += delta
