extends Enemy
class_name YellowKing

## Enum of the Boss's states
enum State {
	IDLE,
	SUMMONING,
	MELEE_ATTACK,
	RANGED_ATTACK
}

## reference to the animated sprite
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

## Max number of total summons ALL enemys can make, is shared
static var TRUE_MAX_SUMMONS: int = 10
## Max number of summons THIS enemy can make, does not override [member TRUE_MAX_SUMMONS]
const MAX_SUMMONS: int = 3
## The number of summons the enemy currently has spawned, cannot excede [member MAX_SUMMONS] or [member TRUE_MAX_SUMMONS]
var current_summons: int = 0

## The current current_state of the boss, uses [member State]
var current_state: State = State.IDLE

## Can the boss fire a projectile?
var can_fire: bool = true
## Can the boss summon an enemy?
var can_summon: bool = true
## Can the boss change states?
var can_swap: bool = true
## Can the boss use a melee attack?
var can_melee: bool = true

## Cooldown for ranged attacks
@export var ranged_cooldown: float = 1.5
## Cooldown for summoning
@export var summoning_cooldown: float = 30
## Cooldown for swapping states
@export var swapping_cooldown: float = 5
## Cooldown for melee attacks
@export var swipping_cooldown: float = 1
## Delay for melee attacks
@export var melee_attack_delay: float = 0.1

## Override of enemy take_damage to avoid summon self-damage
func take_damage(damage: int, source: DamageSource = null, take_offense: bool = true) -> void:
	if source.owner is Enemy:
		return
	super(damage, source, take_offense)

## Override of death function to not destroy summons on death
func die(damage_source: DamageSource = null) -> void:
	for i: Enemy in get_children().filter(func e(a): return a is Enemy):
		i.reparent(get_tree().current_scene)
	super(damage_source)

func _ready() -> void:
	super()
	
	swap()

func _physics_process(delta: float) -> void:
	super(delta)
	current_summons = get_tree().get_nodes_in_group("Summon").size()
	
	get_agro()
	if current_agro != null:
		var dir: Vector2
		dir.x = -1 if current_agro.position < global_position else 1
		if can_swap:
			swap()
		if current_state != State.IDLE:
			transform.x = Vector2(3,0) if dir.x <= 0 else Vector2(-3,0)
		match current_state:
			State.MELEE_ATTACK when not $SummonAttack.active:
				if global_position.distance_to(current_agro.position) < 100:
					if not $MeleeAttack.active and can_melee:
						animated_sprite_2d.play("melee")
						_melee_cooldown()
						await get_tree().create_timer(melee_attack_delay).timeout
						$MeleeAttack.execute()
						SoundManager.play_sfx("res://Sounds/Sword Impact Sound.mp3", false, 55)
						animated_sprite_2d.play("idle")
				elif not $MeleeAttack.active and can_move:
					animated_sprite_2d.play("walk")
					velocity.x = dir.x * 130
			State.RANGED_ATTACK when not $SummonAttack.active:
				animated_sprite_2d.play("dead")
				if global_position.distance_to(current_agro.position) > 450:
					$RangedAttack.active = false
					velocity.x = dir.x * 130
				elif global_position.distance_to(current_agro.position) < 300:
					$RangedAttack.active = false
					velocity.x = -dir.x * 130
				elif can_fire:
					_fire_cooldown()
					$RangedAttack.execute()
			State.SUMMONING:
				if global_position.distance_to(current_agro.position) < 300:
					animated_sprite_2d.play("walk")
					$SummonAttack.active = false
					velocity.x = -dir.x * 130
					
				elif can_summon and current_summons < MAX_SUMMONS and current_summons < TRUE_MAX_SUMMONS:
					animated_sprite_2d.play("summon")
					can_swap = false
					_summon_cooldown()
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
		current_state = State.IDLE

func _fire_cooldown():
	can_fire = false
	if is_inside_tree():
		await get_tree().create_timer(ranged_cooldown).timeout
	can_fire = true

func _melee_cooldown():
	can_melee = false
	if is_inside_tree():
		await get_tree().create_timer(swipping_cooldown).timeout
	can_melee = true
	
func _summon_cooldown():
	can_summon = false
	if is_inside_tree():
		await get_tree().create_timer(summoning_cooldown).timeout
	can_summon = true

## Changes the enemy's current_state to a random one
func swap():
	can_swap = false
	var rand = randi_range(1,4)
	match rand:
		1:
			current_state = State.MELEE_ATTACK
			$RangedAttack.can_shoot = true
		2:
			current_state = State.RANGED_ATTACK
		3 when can_summon:
			current_state = State.SUMMONING
			$RangedAttack.can_shoot = true
		4:
			current_state = State.IDLE
			$RangedAttack.can_shoot = true
		_:
			swap()
			return
		
	
	if is_inside_tree():
		await get_tree().create_timer(swapping_cooldown).timeout
	can_swap = true
