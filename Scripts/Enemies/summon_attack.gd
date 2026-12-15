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
		var new_summon: Enemy = summon.instantiate()
		new_summon.invulnerable = true
		get_tree().current_scene.add_child(new_summon)
		new_summon.add_to_group("Summon")
		new_summon.position = get_parent().position
		new_summon.can_move = false
		await get_tree().create_timer(cooldown).timeout
		new_summon.can_move = true
		new_summon.invulnerable = false
	active = false
	return
