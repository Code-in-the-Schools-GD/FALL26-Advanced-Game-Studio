extends Enemy

enum States {
	IDLE,
	SUMMONING,
	MELEE_ATTACK,
	RANGED_ATTACK
}

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

static var TRUE_MAX_SUMMONS: int = 10
const MAX_SUMMONS: int = 3
var current_summons: int = 0

var state: States = States.IDLE

var can_fire: bool = true
var can_summon: bool = true
var can_swap: bool = true
var can_melee: bool = true

@export var ranged_cooldown: float = 1.5
@export var summoning_cooldown: float = 30
@export var swapping_cooldown: float = 5
@export var swipping_cooldown: float = 1
@export var melee_attack_delay: float = 0.1

func take_damage(damage: int, source: DamageSource = null, take_offense: bool = true) -> void:
	if source.owner is Enemy:
		return
	super(damage, source, take_offense)

func die(damage_source: DamageSource = null) -> void:
	for i: Enemy in get_children().filter(func e(a): return a is Enemy):
		i.reparent(get_tree().current_scene)
	super(damage_source)

func _ready() -> void:
	super()
	
	swap()

func _physics_process(delta: float) -> void:
	super(delta)
	current_summons = get_children().filter(func e(a): return a is Enemy).size()
	
	get_agro()
	if current_agro != null:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		if can_swap:
			swap()
		if state != States.IDLE:
			transform.x = Vector2(3,0) if dir.x <= 0 else Vector2(-3,0)
		match state:
			States.MELEE_ATTACK when not $SummonAttack.active:
				animated_sprite_2d.play("melee")
				if global_position.distance_to(current_agro.position) < 100:
					if not $MeleeAttack.active and can_melee:
						melee_cooldown()
						await get_tree().create_timer(melee_attack_delay).timeout
						$MeleeAttack.execute()
						SoundManager.play_sfx("res://Sounds/Sword Impact Sound.mp3", false, 55)
				elif not $MeleeAttack.active and can_move:
					velocity.x = dir.x * 130
			States.RANGED_ATTACK when not $SummonAttack.active:
				animated_sprite_2d.play("dead")
				if global_position.distance_to(current_agro.position) > 450:
					$RangedAttack.active = false
					velocity.x = dir.x * 130
				elif global_position.distance_to(current_agro.position) < 300:
					$RangedAttack.active = false
					velocity.x = -dir.x * 130
				elif can_fire:
					fire_cooldown()
					$RangedAttack.execute()
			States.SUMMONING:
				if global_position.distance_to(current_agro.position) < 300:
					animated_sprite_2d.play("walk")
					$SummonAttack.active = false
					velocity.x = -dir.x * 130
					
				elif can_summon and current_summons < MAX_SUMMONS and current_summons < TRUE_MAX_SUMMONS:
					animated_sprite_2d.play("summon")
					can_swap = false
					summon_cooldown()
					match randi_range(1,3):
						1: 
							$SummonAttack.summon_path = "res://Scenes/Enemies/mage.tscn"
						2:
							$SummonAttack.summon_path = "res://Scenes/Enemies/feral.tscn"
						3:
							$SummonAttack.summon_path = "res://Scenes/Enemies/shanker.tscn"
					
					await $SummonAttack.execute()
					animated_sprite_2d.play("idle")
					await  get_tree().create_timer(0.3).timeout
					swap()
				else :
					swap()
	else:
		state = States.IDLE

func fire_cooldown():
	can_fire = false
	if is_inside_tree():
		await get_tree().create_timer(ranged_cooldown).timeout
	can_fire = true

func melee_cooldown():
	can_melee = false
	if is_inside_tree():
		await get_tree().create_timer(swipping_cooldown).timeout
	can_melee = true
	
func summon_cooldown():
	can_summon = false
	if is_inside_tree():
		await get_tree().create_timer(summoning_cooldown).timeout
	can_summon = true

func swap():
	can_swap = false
	var rand = randi_range(1,4)
	match rand:
		1:
			state = States.MELEE_ATTACK
		2:
			state = States.RANGED_ATTACK
		3 when can_summon:
			state = States.SUMMONING
		4:
			state = States.IDLE
		_:
			swap()
			return
		
	
	if is_inside_tree():
		await get_tree().create_timer(swapping_cooldown).timeout
	can_swap = true
