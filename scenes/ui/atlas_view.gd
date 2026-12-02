extends Control

signal selection_changed(id: String)

const CURRENT_COLOR: Color = Color("#ffd783")
const ROUTE_COLOR: Color = Color("#547b7c")

var world: Dictionary
var buttons: Dictionary = {}
var current_id: String
var selected_id: String


func configure(catalog: Dictionary) -> void:
	world = catalog
	for id: String in world:
		var location: Dictionary = world[id]
		var button: Button = Button.new()
		button.text = String(location["name"])
		button.flat = false
		button.focus_mode = Control.FOCUS_NONE
		button.size = Vector2(136, 46)
		button.position = atlas_point(location) - button.size * 0.5
		button.pressed.connect(select.bind(id))
		add_child(button)
		buttons[id] = button


func set_current(id: String) -> void:
	current_id = id
	select(id)


func select(id: String) -> void:
	selected_id = id
	for region_id: String in buttons:
		var button: Button = buttons[region_id]
		button.remove_theme_color_override("font_color")
		button.remove_theme_stylebox_override("normal")
		if region_id == current_id or region_id == selected_id:
			var active: bool = region_id == current_id
			var border: Color = CURRENT_COLOR if active else Color("#a4dcd5")
			var tile: StyleBoxFlat = StyleBoxFlat.new()
			tile.bg_color = Color("#463c30") if active else Color("#294f51")
			tile.border_color = border
			tile.set_border_width_all(2)
			tile.set_corner_radius_all(9)
			button.add_theme_stylebox_override("normal", tile)
			button.add_theme_color_override("font_color", border)
	queue_redraw()
	selection_changed.emit(id)


func atlas_point(location: Dictionary) -> Vector2:
	return Vector2(float(location["atlas"][0]), float(location["atlas"][1]))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#142932"))
	for x: int in range(16, int(size.x), 32):
		for y: int in range(16, int(size.y), 32):
			draw_circle(Vector2(x, y), 1.0, Color("#25454b"))
	for id: String in world:
		var location: Dictionary = world[id]
		var start: Vector2 = atlas_point(location)
		for gate: Array in location["portals"]:
			var neighbor: String = String(gate[0])
			if id >= neighbor:
				continue
			var finish: Vector2 = atlas_point(world[neighbor])
			draw_line(start, finish, Color("#0b1a22"), 8.0, true)
			draw_line(start, finish, ROUTE_COLOR, 3.0, true)

	if current_id.is_empty():
		return
	var here: Vector2 = atlas_point(world[current_id])
	var marker: Vector2 = here - Vector2(0, 32)
	draw_circle(marker, 7.0, Color("#463c30"), true, -1, true)
	draw_circle(marker, 4.0, CURRENT_COLOR, true, -1, true)
