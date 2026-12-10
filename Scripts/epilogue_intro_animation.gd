extends AnimatedSprite2D
@export var camera : Node2D 
@export var platforms : Array[CanvasItem]
var num_steps : int = 8 
var step_counter : int = 0
var time : float = -1.4
var starting_pos : Vector2 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	starting_pos = position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if step_counter < num_steps and time < 1.5 and time > 0.0:
		position.y = starting_pos.y + 130*time*(time-1.3)
		position.x = starting_pos.x + 50 * time 
		animation = &"jump"
	if time >= 1.5 + 0.8 * ( 0.5 + (num_steps - step_counter - 1.0) / (2.0 * (num_steps - 1.0))) and step_counter < num_steps:
		step_counter += 1
		starting_pos = position
		time = 0.0
		camera.position = Vector2(0,0)
	if time >= 1.5 and time < 1.7 and step_counter < num_steps :
		var randx = randf()*6.0 - 3.0
		var randy = randf()*6.0 - 3.0
		camera.position = Vector2(randx, randy)
		if step_counter < num_steps -1:
			platforms[step_counter].visible = true;
		animation = &"default"
	time += delta
