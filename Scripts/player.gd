class_name Player extends CombatCharacter



## Speed of the Player
@export var speed = 300.0
## How high the Player jumps
@export var jump_force = -400.0
## The dash's cooldown
@export var dash_cooldown: float = 5.0
## The dash's speed
@export var dash_speed: float = 1500
## The attacks cooldown
@export var attack_cooldown:float = 0


## if the player can crouch or not
var can_crouch: bool = true
## if the player is crouching
var crouching: bool = false
## The Player is dashing or not
var dashing: bool = false
## Arena reference
var arena: Arena = null
## if the Player can dash or not
var can_dash: bool = true
## if the Player can attack or not
var can_attack: bool = true


## The Player's postion
@onready var player_pos: Vector2 = position
## Melee hitbox of the Player
@onready var melee_attack_hitbox: Area2D = $MeleeAttack/Area2D
##
@onready var player_hitbox: CollisionShape2D = $CollisionShape2D
##
@onready var player_sprite: Sprite2D = $Sprite2D

@onready var ui: UI = $UI


func _ready() -> void:
	ui.fade(false, 10)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("test_function_button"):
		# The function to test things
		testing_things_function()
	if Input.is_action_just_pressed("attack") and not is_dead:
		attack(attack_damage)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		if experiences_gravity:
			velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("Jump") and is_on_floor() and not dashing and not is_dead:
		velocity.y = jump_force
	
	var direction := Input.get_axis("Left", "Right")
	if direction and not is_dead:
		if dashing:
			velocity.y = 0
		velocity.x = direction * dash_speed if dashing else speed * direction
		for i: AudioStreamPlayer in AudioManagement.get_children():
			i.get_stream()
			if not str(i.get_stream()) == "res://Sounds/Player Run -- MP3.mp3":
				break
				print(str(i.get_stream()))
			else:
				print("something")
				return
	else:
		velocity.x = move_toward(velocity.x, 0, speed / 1.0 if is_on_floor() else 10.0)
	
	if direction and not is_dead:
		scale.x = direction
		if direction == 1:
			transform.x = Vector2(1,0)
		else:
			transform.x = Vector2(-1,0)
	
	# If the Player pushes the dash button they dash
	if Input.is_action_just_pressed("Dash") and not dashing and not is_dead:
		var airtime: bool =  false
		if can_dash and direction:
			can_dash = false
			dashing = true
			invulnerable =  true
			if not is_on_floor():
				airtime = true
			await get_tree().create_timer(0.175).timeout
			dashing = false
			invulnerable = false
			if not airtime:
				await get_tree().create_timer(dash_cooldown).timeout
				can_dash = true
			else:
				airtime = false
				while not is_on_floor():
					await get_tree().process_frame
				can_dash = true

	
	# If the player pushes the crouch button they crouch
	if Input.is_action_just_pressed("crouch") and not dashing and not is_dead:
		if can_crouch:
			if not crouching:
				crouching = true
				player_sprite.scale = Vector2(0.32, 0.18)
				player_hitbox.shape.size = Vector2(38,25)
				player_hitbox.position.y += 12.5
				player_sprite.position.y += 12.5
			elif crouching:
				crouching = false
				player_hitbox.shape.size = Vector2(38,50)
				player_sprite.scale = Vector2(0.32, 0.36)
				player_hitbox.position.y -= 12.5
				player_sprite.position.y -= 12.5
	
	decide_animation(direction)
	
	move_and_slide()


func decide_animation(dir: float) -> void:
	if is_dead:
		if not $AnimatedSprite2D.is_playing():
			$AnimatedSprite2D.play("ded")
		return
	
	if not ($AnimatedSprite2D.is_playing() and $AnimatedSprite2D.animation == &"fight"):
		if is_on_floor():
			if is_zero_approx(dir):
				$AnimatedSprite2D.play("default")
			else:
				$AnimatedSprite2D.play("walk")
		else:
			$AnimatedSprite2D.play("jump")


@warning_ignore("unused_parameter")
## Does the melee attack
func attack(melee_attack_damage: int, damage_source: DamageSource = null, take_offense := false) -> void:
	$MeleeAttack.execute()
	SoundManager.play_sfx("res://Sounds/NEW Hit -- MP3.mp3")
	if not $MeleeAttack.active:
		$AnimatedSprite2D.play("fight")



@warning_ignore("unused_parameter")
## kills the Player
func die(damage_source: DamageSource = null) -> void:
	if is_dead:
		return
	print("you got fried by", damage_source)
	$AnimatedSprite2D.play("die")
	is_dead = true
	await $AnimatedSprite2D.animation_finished
	await get_tree().create_timer(1).timeout
	await ui.fade()
	get_tree().reload_current_scene.call_deferred()


func fall_into_hazard(hazard: Hazard) -> void:
	health -= hazard.damage
	if health <= 0:
		die(hazard.damage_source)
	else:
		teleport_to_last_safe_position()


func testing_things_function(): ## its a function for testing things test things like functions with it
	take_damage(1)
