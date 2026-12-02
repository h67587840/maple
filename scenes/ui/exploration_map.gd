extends CanvasLayer

signal portal_requested
signal travel_requested(id: String)
signal visibility_toggled(open: bool)

const Region = preload("res://scenes/maps/region.gd")
const MiniMap = preload("res://scenes/ui/minimap_view.gd")
const Atlas = preload("res://scenes/ui/atlas_view.gd")
const Keyboard = preload("res://scripts/components/keyboard_bindings.gd")

var world: Dictionary
var active_id: String

@onready var minimap: MiniMap = %MiniMap
@onready var atlas: Atlas = %Atlas
@onready var overlay: Control = %Overlay
@onready var portal_button: Button = %PortalButton


func _ready() -> void:
	%ShowAtlas.pressed.connect(toggle_atlas)
	%CloseAtlas.pressed.connect(toggle_atlas)
	atlas.selection_changed.connect(update_details)
	portal_button.pressed.connect(func() -> void: portal_requested.emit())
	%Fly.pressed.connect(fly_to_selection)
	refresh_shortcut()


func refresh_shortcut() -> void:
	%ShowAtlas.text = "大地圖 " + Keyboard.label_for(&"toggle_world_map")


func configure(catalog: Dictionary) -> void:
	world = catalog
	atlas.configure(world)


func set_region(id: String, region: Region, player: Node2D, camera: Camera2D) -> void:
	active_id = id
	var location: Dictionary = world[id]
	%RegionName.text = String(location["name"])
	%RegionKind.text = String(location["terrain"])
	minimap.region = region
	minimap.player = player
	minimap.camera = camera
	atlas.set_current(id)


func show_portal(destination: String) -> void:
	show_interaction("" if destination.is_empty() else "%s  前往%s" % [Keyboard.label_for(&"move_up"), destination])


func show_interaction(caption: String) -> void:
	portal_button.visible = not caption.is_empty()
	portal_button.text = caption


func update_details(id: String) -> void:
	var location: Dictionary = world[id]
	var neighbors: PackedStringArray = []
	for gate: Array in location["portals"]:
		var next_zone: Dictionary = world[String(gate[0])]
		neighbors.append(String(next_zone["name"]))
	var badge: String = "目前位置" if id == active_id else String(location["terrain"])
	var level: int = int(location["level"])
	var difficulty: String = "安全區" if level == 0 else "建議 Lv. %d+" % level
	%Details.text = "%s　·　%s　·　%s" % [String(location["name"]), badge, difficulty]
	%Routes.text = "連接區域　" + " ／ ".join(neighbors)
	%Fly.disabled = id == active_id
	%Fly.text = "已在此區域" if id == active_id else "飛往 " + String(location["name"])


func fly_to_selection() -> void:
	if not overlay.visible or atlas.selected_id == active_id or not world.has(atlas.selected_id):
		return
	var destination: String = atlas.selected_id
	toggle_atlas()
	travel_requested.emit(destination)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_world_map") or (
		overlay.visible and event.is_action_pressed(&"ui_cancel")
	):
		toggle_atlas()
		get_viewport().set_input_as_handled()


func toggle_atlas() -> void:
	if not overlay.visible and get_tree().paused:
		return
	overlay.visible = not overlay.visible
	get_tree().paused = overlay.visible
	visibility_toggled.emit(overlay.visible)
	if overlay.visible:
		atlas.set_current(active_id)


func _exit_tree() -> void:
	if is_instance_valid(overlay) and overlay.visible:
		get_tree().paused = false
