extends Enemy

@export var attack_delay: float = 0.5

func _ready() -> void:
	super()

func _physics_process(delta: float) -> void:
	super(delta)
	
	get_agro()
	
	if current_agro != null:
		await get_tree().create_timer(attack_delay).timeout
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		print(global_position.distance_to(current_agro.position))
		if global_position.distance_to(current_agro.position) < 130:
			if not $MeleeAttack.active:
				$MeleeAttack.execute()
		else:
			velocity.x = dir.x * 130
		
		for node: Node in get_children():
			if node is MeleeAttack:
				if node.flippable:
					node.scale.x = dir.x
