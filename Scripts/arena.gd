extends Area2D
## Script for spawning enemies using an Area2D as the bountry
class_name Arena

## Fires when all enemies in a wave are cleared
signal wave_cleared

## The waves the player will fight [br]
## Can be done in scene (with nodes) or in the Inspector
@export var waves: Array[Array]
## Enables and disables enemy spawning
@export var enabled: bool = true

var current_wave: int
var amount_defeated: int
var completed_arena: bool = false

@onready var player_ref: Player = get_tree().get_first_node_in_group("Player")


func _ready() -> void:
	body_entered.connect(start_arena)
	
	for wave_idx: int in $Waves.get_child_count():
		for enemy: Enemy in $Waves.get_child(wave_idx).get_children():
			if wave_idx > waves.size() - 1:
				waves.append([])
			waves[wave_idx].append(enemy)
			enemy.disabled = true
	
	for wave: Array in waves:
		for enemy: Enemy in wave:
			enemy.arena = self
			enemy.disabled = true
	
	await get_tree().process_frame
	if not get_overlapping_bodies().is_empty():
		start_arena(player_ref)


func start_arena(player: Player):
	print(player)
	if player.arena != null or completed_arena or !enabled:
		return
	
	player.arena = self
	
	#for wall: StaticBody2D in get_node("Walls").get_children():
		#wall.get_child(0).set_deferred("disabled", false)
	
	for wave_idx: int in waves.size():
		current_wave = wave_idx
		var contents: Array[Enemy]
		contents.assign(waves[wave_idx])
		
		for enemy in contents:
			enemy.disabled = false
			enemy.dead.connect(enemy_dead, CONNECT_ONE_SHOT)
		
		await wave_cleared
	
	#for wall: StaticBody2D in get_node("Walls").get_children():
		#wall.get_child(0).set_deferred("disabled", true)
	
	player.arena = null
	completed_arena = true
	Globals.continue_to_next_act()


func enemy_dead():
	amount_defeated += 1
	if amount_defeated >= waves[current_wave].size():
		wave_cleared.emit()
		amount_defeated = 0
