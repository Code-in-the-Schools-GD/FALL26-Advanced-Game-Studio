extends Enemy

func _ready() -> void:
	super()

func _physics_process(delta: float) -> void:
	super(delta)
	
	get_agro()
	
	if current_agro != null:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		
		if global_position.distance_to(current_agro.position) < 500:
			velocity.x += 500 * delta * dir.x
			velocity.y -= 150
		
		if global_position.distance_to(current_agro.position) < 130:
			if not $MeleeAttack.active:
				$MeleeAttack.execute()
		else:
			velocity.x = dir.x * 130
		
		for node: Node in get_children():
			if node is MeleeAttack:
				if node.flippable:
					node.scale.x = dir.x
