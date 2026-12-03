extends Attack
class_name SummonAttack

var can_attack: bool = true

@export var flippable: bool = true
@export var attack_time: float = 1.0
@export var attack_delay: float = 0.5
@export var base_damage: int = 10
@export var area: Area2D
@export var summon_path: String

func execute() -> void:
	if active: return
	active = true
	await get_tree().create_timer(attack_delay).timeout
	var summon = load(summon_path)
	if is_inside_tree():
		await get_tree().create_timer(attack_time).timeout
		get_parent().add_child(summon.instantiate())
		await get_tree().create_timer(cooldown).timeout
	active = false
