extends TextureRect
var time : float = 0.0
var animation_counter : int = 1
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_counter = 1
	time = 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if time > 0.03:
		texture = load("res://Sprites/Stages/Epilogue/Ripple Animation/ripple_" + str(animation_counter)+ ".png")
		animation_counter += 1
		time = 0.0
	time += delta
	if animation_counter > 9:
		queue_free()
