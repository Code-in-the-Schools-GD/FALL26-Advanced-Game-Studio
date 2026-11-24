class_name Player extends CombatCharacter



## Speed of the Player
@export var speed = 300.0
## How high the Player jumps
@export var jump_force = -400.0
## The dash's cooldown
@export var dash_cooldown: float = 5.0
## The dash's speed
@export var dash_speed: float = 1500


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
## if the Player is title card or not
var i_frames: bool = false


## The Player's postion
@onready var player_pos: Vector2 = position
## Melee hitbox of the Player
@onready var melee_attack_hitbox: Area2D = $MeleeAttack/Area2D
##
@onready var player_hitbox: CollisionShape2D = $CollisionShape2D
##
@onready var player_sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	pass


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("test_function_button"):
		## The function to test things
		testing_things_function()
	if Input.is_action_just_pressed("mouse_1"):
		attack(1)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	if not is_on_floor() and experiences_gravity:
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor() and not dashing:
		velocity.y = jump_force

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("Left", "Right")
	if direction:
		if dashing:
			velocity.y = 0
		velocity.x = direction * dash_speed if dashing else speed * direction
	else:
		velocity.x = move_toward(velocity.x, 0, speed / 1.0 if is_on_floor() else 10.0)


	if direction:
		scale.x = direction
		if direction == 1:
			transform.x = Vector2(1,0)
		else:
			transform.x = Vector2(-1,0)

## If the Player pushes the dash button they dash
	if Input.is_action_just_pressed("Dash") and not dashing:
		if can_dash and direction:
			can_dash = false
			dashing = true
			i_frames =  true
			await get_tree().create_timer(0.175).timeout
			dashing = false
			i_frames = false
			await get_tree().create_timer(dash_cooldown).timeout
			can_dash = true


	# If the player pushes the crouch button they crouch
	if Input.is_action_just_pressed("crouch") and not dashing:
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

	move_and_slide()


@warning_ignore("unused_parameter")
## Does the melee attack
func attack(melee_attack_damage: int, damage_source: DamageSource = null, take_offense := false) -> void:
	$MeleeAttack.execute()


@warning_ignore("unused_parameter")
## kills the Player
func die(damage_source: DamageSource = null) -> void:
	print("you got fried by", damage_source)
	get_tree().reload_current_scene.call_deferred()


func fall_into_hazard(hazard: Hazard) -> void:
	health -= hazard.damage
	if health <= 0:
		die(hazard.damage_source)
	else:
		teleport_to_last_safe_position()


func testing_things_function(): ## its a function for testing things test things like functions with it
	die(null)
