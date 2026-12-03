class_name MeleeAttack extends Attack


var can_attack: bool = true

@export var flippable: bool = true
@export var attack_time: float = 1.0
@export var attack_delay: float = 0.5
@export var base_damage: int = 10
@export var area: Area2D



func execute() -> void:
	if active: return
	active = true
	await get_tree().create_timer(attack_delay).timeout
	for node: Node2D in get_targeted_nodes():
		if not node.is_ancestor_of(self): attack_node(node)
	area.body_entered.connect(attack_node)
	if is_inside_tree():
		await get_tree().create_timer(attack_time).timeout
		area.body_entered.disconnect(attack_node)
		await get_tree().create_timer(cooldown).timeout
	active = false


func attack_node(node: Node2D) -> void:
	if node is CombatCharacter and node != attribution and can_attack:
		SoundManager.play_sfx("res://Sounds/Sword Impact Sound.mp3", false, 55)
		node.take_damage(get_damage(node), damage_source)


func get_targeted_nodes() -> Array[Node2D]:
	return area.get_overlapping_bodies()


func get_damage(_node: Node2D) -> int:
	return base_damage
