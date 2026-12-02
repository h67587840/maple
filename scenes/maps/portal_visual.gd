extends Node2D

const GLOW = preload("res://assets/world/portal_glow.gdshader")

var glow_material: ShaderMaterial


func _ready() -> void:
	var light: ColorRect = ColorRect.new()
	light.position = Vector2(-54, -114)
	light.size = Vector2(108, 123)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow_material = ShaderMaterial.new()
	glow_material.shader = GLOW
	light.material = glow_material
	add_child(light)


func _draw() -> void:
	var dark: Color = Color("#17262b")
	var stone: Color = Color("#586b67")
	var trim: Color = Color("#c6ae7b")
	draw_arc(Vector2(0, -57), 32, PI, TAU, 40, dark, 14.0, true)
	draw_line(Vector2(-32, -57), Vector2(-32, -4), dark, 14.0, true)
	draw_line(Vector2(32, -57), Vector2(32, -4), dark, 14.0, true)
	draw_arc(Vector2(0, -57), 32, PI, TAU, 40, stone, 8.0, true)
	draw_line(Vector2(-32, -57), Vector2(-32, -4), stone, 8.0, true)
	draw_line(Vector2(32, -57), Vector2(32, -4), stone, 8.0, true)
	draw_arc(Vector2(0, -57), 35, PI, TAU, 40, trim, 2.0, true)
	draw_line(Vector2(-39, -3), Vector2(39, -3), trim, 5.0, true)


func highlight(selected: bool) -> void:
	glow_material.set_shader_parameter("focus", 1.0 if selected else 0.0)
