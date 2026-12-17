extends Enemy

enum State {
	CASTING,
	DYING,
	IDLE,
	WALKING
}

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var can_fire = true
var current_state: State = State.IDLE

@export var cooldown: float = 1.5

func die(damage_source: DamageSource = null) -> void:
	current_state = State.DYING
	await do_animations()
	super(damage_source)

func _ready() -> void:
	super()
	
	fire_cooldown()

func _physics_process(delta: float) -> void:
	super(delta)
	
	get_agro()
	
	if current_state == State.DYING:
		return
	
	if current_agro != null and current_state:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		#print(global_position.distance_to(current_agro.position))
		if global_position.distance_to(current_agro.position) > 450:
			current_state = State.WALKING
			$RangedAttack.active = false
			velocity.x = dir.x * 130
		elif global_position.distance_to(current_agro.position) < 300:
			current_state = State.WALKING
			$RangedAttack.active = false
			velocity.x = -dir.x * 130
		elif can_fire:
			current_state = State.CASTING
			fire_cooldown()
			await $RangedAttack.execute()
			current_state = State.IDLE
	else:
		current_state = State.IDLE
	await do_animations()


func fire_cooldown():
	can_fire = false
	if is_inside_tree():
		await get_tree().create_timer(cooldown).timeout
	can_fire = true


func do_animations():
	match current_state:
		State.IDLE:
			animated_sprite_2d.play("Idle")
		State.CASTING:
			animated_sprite_2d.play("Cast")
		State.DYING:
			animated_sprite_2d.play("Die")
			await animated_sprite_2d.animation_finished
		State.WALKING:
			animated_sprite_2d.play("Walk")
	return
