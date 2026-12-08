extends Enemy

@export var attack_cooldown: float = 0.25

@export var attack_delay: float = 0.1

var can_attack: bool = true
var can_change_dir: bool = true

func _ready() -> void:
	super()

func _physics_process(delta: float) -> void:
	super(delta)
	
	get_agro()
	
	if current_agro != null:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		if global_position.distance_to(current_agro.position) < 100:
			if not $MeleeAttack.active and can_attack:
				await get_tree().create_timer(attack_delay).timeout
				$MeleeAttack.execute()
				cooldown(attack_cooldown)
				SoundManager.play_sfx("res://Sounds/Sword Impact Sound.mp3", false, 55)
		elif not $MeleeAttack.active and can_move:
			velocity.x = dir.x * 130
		
		for node: Node in get_children():
			if node is MeleeAttack:
				if node.flippable:
					node.scale.x = dir.x
	elif can_change_dir:
		rand_walk()
		

func cooldown(t: float):
	can_attack = false
	await get_tree().create_timer(t).timeout
	can_attack = true

func rand_walk():
	can_change_dir = false
	var dir = ((randf() - 0.5) * 4)
	while abs(dir) < 0.1:
		dir = ((randf() - 0.5) * 4)
	velocity.x = 130 * dir
	await get_tree().create_timer(randf()*5).timeout
	can_change_dir = true
