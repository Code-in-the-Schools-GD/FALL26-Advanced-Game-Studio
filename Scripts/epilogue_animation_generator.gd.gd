extends Node

@export var viewport_a: SubViewport
@export var viewport_b: SubViewport

@export var pass_a: TextureRect
@export var pass_b: TextureRect

@export var output: Sprite2D

@export var candidate_count: int = 5
const LINE_COUNT := 60000
const LINES_FILE := "res://lines.json"


var material_a: ShaderMaterial
var material_b: ShaderMaterial

var current_texture: Texture2D
var reference_image: Image

var use_a: bool = true
var time: float = 0.0
var colorindex: int = 0
var searching: bool = false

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
	generate_lines()

func generate_lines() -> void:
	var lines: Array[Dictionary] = []

	var current_image: Image = current_texture.get_image()

	for i in range(LINE_COUNT):
		var best_line = find_best_line(current_image)
		print(i)
		lines.append({
			"a": [best_line[0].x, best_line[0].y],
			"b": [best_line[1].x, best_line[1].y],
		})
		apply_line(best_line[0], best_line[1])

	var file := FileAccess.open(LINES_FILE, FileAccess.WRITE)
	file.store_string(JSON.stringify(lines))
	file.close()
func random_edge_point() -> Vector2:
	match randi_range(0, 3):
		0:
			return Vector2(randi_range(0, 1919), 0)
		1:
			return Vector2(randi_range(0, 1919), 1079)
		2:
			return Vector2(0, randi_range(0, 1079))
		3:
			return Vector2(1919, randi_range(0, 1079))
	return Vector2.ZERO


func random_edge_line() -> Array:
	return [random_edge_point(), random_edge_point()]


func get_line_color() -> Color:
	match colorindex:
		0:
			return Color(1.0/16.0, 0.0, 0.0, 1.0)
		1:
			return Color(0.0, 1.0/16.0, 0.0, 1.0)
		2:
			return Color(0.0, 0.0, 1.0/16.0, 1.0)
	return Color.RED


func pixel_error(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)


func candidate_error(first: Vector2, second: Vector2, color: Color, current_image: Image) -> float:
	var x0: int = first.x
	var y0: int = first.y
	var x1: int = second.x
	var y1: int = second.y
	var dx: int = abs(x1 - x0)
	var dy: int = abs(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var err: int = dx - dy
	var total_error: float = 0.0
	while true:
		var current: Color = current_image.get_pixel(x0, y0)
		var reference: Color = reference_image.get_pixel(x0, y0)
		var after := Color(clampf(current.r + color.r, 0.0, 1.0), clampf(current.g + color.g, 0.0, 1.0), clampf(current.b + color.b, 0.0, 1.0), current.a)
		total_error += (pixel_error(after, reference) - pixel_error(current, reference))
		if x0 == x1 and y0 == y1:
			break
		var e2: int = 2 * err
		if e2 > -dy:
			err -= dy
			x0 += sx
		if e2 < dx:
			err += dx
			y0 += sy
	return total_error


func find_best_line(current_image: Image) -> Array:
	var best_error: float = INF
	var best_first: Vector2 = Vector2.ZERO
	var best_second: Vector2 = Vector2.ZERO
	var color: Color = get_line_color()
	for i in range(candidate_count):
		var line: Array = random_edge_line()
		var first: Vector2 = line[0]
		var second: Vector2 = line[1]
		var error: float = candidate_error(first, second, color, current_image)
		if error < best_error:
			best_error = error
			best_first = first
			best_second = second
	return [best_first, best_second, best_error]


func set_line_parameters(material: ShaderMaterial, first: Vector2, second: Vector2, color: Color) -> void:
	material.set_shader_parameter("input_texture", current_texture)
	material.set_shader_parameter("point_a",first)
	material.set_shader_parameter("point_b", second)
	material.set_shader_parameter("line_color", color)


func apply_line(first: Vector2, second: Vector2) -> void:
	var color: Color = get_line_color()
	var material: ShaderMaterial
	var viewport: SubViewport
	if use_a:
		material = material_a
		viewport = viewport_a
	else:
		material = material_b
		viewport = viewport_b
	set_line_parameters(material, first, second, color)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	current_texture = viewport.get_texture()
	output.texture = current_texture
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	use_a = not use_a
	colorindex = (colorindex + 1) % 3
