extends Enemy

var can_fire = true

@export var cooldown: float = 1.5

func _ready() -> void:
	super()
	
	fire_cooldown()

func _physics_process(delta: float) -> void:
	super(delta)
	
	get_agro()
	
	if current_agro != null:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		#print(global_position.distance_to(current_agro.position))
		if global_position.distance_to(current_agro.position) > 450:
			$RangedAttack.active = false
			velocity.x = dir.x * 130
		elif global_position.distance_to(current_agro.position) < 300:
			$RangedAttack.active = false
			velocity.x = -dir.x * 130
		elif can_fire:
			fire_cooldown()
			$RangedAttack.execute()
			


func fire_cooldown():
	can_fire = false
	if is_inside_tree():
		await get_tree().create_timer(cooldown).timeout
	can_fire = true
