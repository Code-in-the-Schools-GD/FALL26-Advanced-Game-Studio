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

@export var ranged_cooldown: float = 1.5
@export var summoning_cooldown: float = 30
@export var swapping_cooldown: float = 5

func take_damage(damage: int, source: DamageSource = null, take_offense: bool = true) -> void:
	if source.owner is Enemy:
		return
	super(damage, source, take_offense)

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
		match state:
			States.MELEE_ATTACK:
				animated_sprite_2d.play("melee")
			States.RANGED_ATTACK:
				animated_sprite_2d.play("dead")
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
				swap()
	else:
		state = States.IDLE

func fire_cooldown():
	can_fire = false
	if is_inside_tree():
		await get_tree().create_timer(ranged_cooldown).timeout
	can_fire = true
	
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
