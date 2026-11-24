extends Enemy

@export var lunge_cooldown: int = 3


var can_jump: bool = true

func _ready() -> void:
	super()

func _physics_process(delta: float) -> void:
	super(delta)
	
	get_agro()
	
	if current_agro != null:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		if global_position.distance_to(current_agro.position) < 500 and is_on_floor() and can_jump:
			can_move = false
			velocity.x = 500 * dir.x
			print(velocity)
			velocity.y -= 300
			jump_cooldown()
		
		if global_position.distance_to(current_agro.position) < 130:
			can_move = true
			if not $MeleeAttack.active:
				$MeleeAttack.execute()
		elif is_on_floor() and can_move:
			velocity.x = dir.x * 130
		
		for node: Node in get_children():
			if node is MeleeAttack:
				if node.flippable:
					node.scale.x = dir.x


func jump_cooldown():
	can_jump = false
	await get_tree().create_timer(lunge_cooldown).timeout
	can_jump = true
