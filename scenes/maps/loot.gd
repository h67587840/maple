extends Node2D

var item: String


func _ready() -> void:
	z_index = 1
	var expire: SceneTreeTimer = get_tree().create_timer(50.0, false)
	expire.timeout.connect(queue_free)
	add_to_group(&"field_loot")


func _draw() -> void:
	var shape: PackedVector2Array = PackedVector2Array([
		Vector2(0, -18), Vector2(11, -11), Vector2(9, -3),
		Vector2(0, 0), Vector2(-9, -3), Vector2(-11, -11)
	])
	draw_colored_polygon(shape, Color("#172630"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -15), Vector2(8, -10), Vector2(6, -4),
		Vector2(0, -2), Vector2(-6, -4), Vector2(-8, -10)
	]), Color("#f7cb73"))
	draw_rect(Rect2(-2, -12, 4, 4), Color("#fff4cb"))
