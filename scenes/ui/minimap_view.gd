extends Control

const Region = preload("res://scenes/maps/region.gd")
const HERE: Color = Color("#ffdc82")

var region: Region
var player: Node2D
var camera: Camera2D


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var area: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(area, Color("#17252f"))
	if not is_instance_valid(region):
		return
	var inset: Rect2 = area.grow(-7.0)
	var scale_to_map: Vector2 = inset.size / Vector2(region.region_width, Region.GROUND + 35.0)
	var left: float = clampf(camera.get_screen_center_position().x - 640.0, 0.0, region.region_width - 1280.0)
	var view_box: Rect2 = Rect2(inset.position + Vector2(left * scale_to_map.x, 0),
		Vector2(1280.0 * scale_to_map.x, inset.size.y))
	draw_rect(view_box, Color("#2b4247"))
	for ledge: Rect2 in region.terrain:
		var start: Vector2 = inset.position + ledge.position * scale_to_map
		draw_line(start, start + Vector2(ledge.size.x * scale_to_map.x, 0), Color("#93babb"), 2.0)
	for gate: Vector2 in region.portal_positions:
		var point: Vector2 = inset.position + gate * scale_to_map - Vector2(0, 7)
		draw_rect(Rect2(point - Vector2(3, 3), Vector2(6, 6)), Color("#66e0cf"))

	var marker: Vector2 = inset.position + (player.global_position - Vector2(0, 34)) * scale_to_map
	draw_circle(marker, 6.0, Color("#192021"), true, -1, true)
	draw_circle(marker, 4.0, HERE, true, -1, true)
	draw_rect(area, Color("#51727a"), false, 1.0)
