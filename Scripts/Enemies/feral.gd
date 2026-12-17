extends Enemy

enum State {
	DYING,
	IDLE,
	LUNGING,
	WALKING
}

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@export var lunge_cooldown: int = 3


var can_jump: bool = true
var current_state = State.IDLE

func _ready() -> void:
	super()


func _physics_process(delta: float) -> void:
	super(delta)
	
	get_agro()
	
	if not can_move and is_on_floor():
		velocity.x = lerp(velocity.x, 0.0, 1.0)
	
	if is_on_floor():
		$MeleeAttack.can_attack = false
	
	if current_agro != null:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		if global_position.distance_to(current_agro.position) < 500 and is_on_floor() and can_jump:
			can_move = false
			velocity.x = 500 * dir.x
			velocity.y -= 300
			jump_cooldown()
			if not $MeleeAttack.active:
				$MeleeAttack.execute()
				SoundManager.play_sfx("res://Sounds/Sword Impact Sound.mp3", false, 55)
		
		if not can_jump and is_on_floor():
			can_move = false
		elif is_on_floor():
			can_move = true
		
		if global_position.distance_to(current_agro.position) < 130:
			can_move = true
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


func do_animations():
	match current_state:
		State.IDLE:
			animated_sprite_2d.play("Idle")
		State.LUNGING:
			animated_sprite_2d.play("Lunge")
		State.DYING:
			animated_sprite_2d.play("Die")
			await animated_sprite_2d.animation_finished
		State.WALKING:
			animated_sprite_2d.play("Walk")
	return
