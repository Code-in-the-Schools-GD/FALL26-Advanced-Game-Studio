class_name Projectile extends CharacterBody2D


signal landed(on: Node2D)

@export var resource: ProjectileResource

var damage_source: ProjectileDamageSource

var proj_owner: Node2D

var in_air := true


func _ready() -> void:
	damage_source = ProjectileDamageSource.new()
	damage_source.owner = proj_owner


func _physics_process(delta: float) -> void:
	
	if !velocity.is_finite():
		velocity = Vector2.ZERO
	
	if in_air:
		if resource.experiences_gravity:
			velocity += get_gravity() * delta * 0.6
		
		if resource.can_rotate:
			set_rot()
		
		move_and_slide()


func set_rot() -> void:
	if not velocity.is_finite():
		rotation = 0.0
		return
	
	if is_zero_approx(velocity.x):
		rotation = (3 * PI / 2) + (0.0 if velocity.y < 0 else PI)
	else:
		rotation = atan(velocity.y / velocity.x)
		if velocity.x < 0:
			rotation += PI
	
	if is_nan(rotation):
		rotation = 0.0


func land(on: Node2D):
	if in_air:
		landed.emit(on)
		in_air = false
		if on is CombatCharacter:
			on.take_damage(resource.damage, damage_source)
			queue_free()
