class_name SpotLight extends PointLight2D


@export var target: Node2D

#var cr := ColorRect.new()

var point_pos: Vector2


func _init() -> void:
	texture = preload("res://Resources/Textures/spotlight.tres")
	scale.y = 30
	scale.x = 3
	offset.y = -30
	point_pos = position + offset * scale


#func _ready() -> void:
	#get_tree().current_scene.add_child.call_deferred(cr)
	#cr.size = Vector2.ONE * 200


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	
	visible = target.visible
	
	position = target.position
	point_pos = point_pos.lerp(target.position + offset * scale, delta)
	#cr.position = point_pos
	#rotation = target.position.direction_to(position + offset * scale).angle() + PI/2
	
	rotation = -atan((point_pos.x - target.position.x) / (point_pos.y - target.position.y))
