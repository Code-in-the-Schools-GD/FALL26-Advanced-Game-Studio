extends Enemy

static var TRUE_MAX_SKELETONS: int = 10
const MAX_SKELETONS: int = 3
var current_skeletons: int = 0

var can_fire = true

@export var cooldown: float = 1.5

func _ready() -> void:
	super()
	
	fire_cooldown()

func _physics_process(delta: float) -> void:
	super(delta)
	current_skeletons = get_children().filter(func e(a): return a is Enemy).size()
	
	get_agro()
	
	if current_agro != null:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		if global_position.distance_to(current_agro.position) < 300:
			$SummonAttack.active = false
			velocity.x = -dir.x * 130
		elif can_fire and current_skeletons < MAX_SKELETONS and current_skeletons < TRUE_MAX_SKELETONS:
			fire_cooldown()
			$SummonAttack.execute()

func fire_cooldown():
	can_fire = false
	if is_inside_tree():
		await get_tree().create_timer(cooldown).timeout
	can_fire = true
