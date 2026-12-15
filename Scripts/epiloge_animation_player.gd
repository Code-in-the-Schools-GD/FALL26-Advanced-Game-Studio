extends Node

@export var viewport_a: SubViewport
@export var viewport_b: SubViewport

@export var pass_a: TextureRect
@export var pass_b: TextureRect

@export var output: Sprite2D

var material_a: ShaderMaterial
var material_b: ShaderMaterial

var current_texture: Texture2D
var reference_image: Image

var use_a: bool = true
var time: float = 0.0
var colorindex: int = 0
var searching: bool = false

const LINES_FILE := "res://lines.json"

var lines: Array = []
var line_index := 0 


func _ready() -> void:
	material_a = pass_a.material as ShaderMaterial
	material_b = pass_b.material as ShaderMaterial
	current_texture = load("res://Sprites/Stages/Act I/black.png")
	output.texture = current_texture
	var reference_texture: Texture2D = load("res://Sprites/Stages/Epilogue/reference_image.png")
	reference_image = reference_texture.get_image()
	reference_image.convert(Image.FORMAT_RGBA8)
	viewport_a.render_target_update_mode = SubViewport.UPDATE_DISABLED
	viewport_b.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var file := FileAccess.open(LINES_FILE, FileAccess.READ)
	lines = JSON.parse_string(file.get_as_text())
	file.close()


func set_line_parameters(material: ShaderMaterial, firstpoints: Array[Vector2], secondpoints: Array[Vector2], colors: Array[Color]) -> void:
	material.set_shader_parameter("input_texture", current_texture)
	material.set_shader_parameter("point_a",firstpoints)
	material.set_shader_parameter("point_b", secondpoints)
	material.set_shader_parameter("line_color", colors)


func _physics_process(delta: float) -> void:
	time += delta
	if time <= 25.0 or time >= 29.0:
		return
	if searching:
		return
	var firstpoints : Array[Vector2] 
	var secondpoints : Array[Vector2]
	for i in range(1,10):
		var line: Dictionary = lines[line_index]
		firstpoints.append(Vector2(line["a"][0], line["a"][1]))
		secondpoints.append(Vector2(line["b"][0], line["b"][1]))
		line_index += 1
	apply_lines(firstpoints, secondpoints)
	searching = false


func get_line_color() -> Color:
	match colorindex:
		0:
			return Color(0.5, 0.0, 0.0, 1.0)
		1:
			return Color(0.0, 0.5, 0.0, 1.0)
		2:
			return Color(0.0, 0.0, 0.5, 1.0)
	return Color.RED


func apply_lines(firstpoints: Array[Vector2], secondpoints: Array[Vector2]) -> void:
	var colors : Array[Color] = []
	for i in range(1,10):
		colors.append(get_line_color())
		colorindex = (colorindex + 1) % 3
	var material: ShaderMaterial
	var viewport: SubViewport
	if use_a:
		material = material_a
		viewport = viewport_a
	else:
		material = material_b
		viewport = viewport_b
	set_line_parameters(material, firstpoints, secondpoints, colors)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	current_texture = viewport.get_texture()
	output.texture = current_texture
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	use_a = not use_a
