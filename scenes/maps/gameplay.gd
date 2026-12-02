extends Node2D

const CharacterStats = preload("res://scenes/player/character_stats.gd")
const Player = preload("res://scenes/player/player.gd")
const Region = preload("res://scenes/maps/region.gd")
const MapUI = preload("res://scenes/ui/exploration_map.gd")
const START_REGION: String = "windhaven"
const PORTAL_OFFSET: float = 88.0

var profile: CharacterStats
var world: Dictionary
var monster_table: Dictionary
var active_id: String
var region: Region
var nearby_gate: Array = []
var switching: bool = false

@onready var player: Player = $Player
@onready var camera: Camera2D = $Player/Camera
@onready var map_ui: MapUI = $ExplorationMap


func _enter_tree() -> void:
	$Player.profile = profile
	$HUD.profile = profile


func _ready() -> void:
	world = JSON.parse_string(FileAccess.get_file_as_string("res://data/world.json"))
	monster_table = JSON.parse_string(FileAccess.get_file_as_string("res://data/monsters.json"))
	map_ui.configure(world)
	map_ui.portal_requested.connect(activate_portal)
	load_region(START_REGION, "")


func _physics_process(_delta: float) -> void:
	if switching:
		return
	var gate: Array = region.portal_near(player.global_position)
	if gate != nearby_gate:
		nearby_gate = gate
		region.highlight_portal(gate)
		var destination: String = "" if gate.is_empty() else String(world[String(gate[0])]["name"])
		map_ui.show_portal(destination)

	if Input.is_action_just_pressed(&"move_up"):
		activate_portal()


func activate_portal() -> void:
	if switching or get_tree().paused:
		return
	var gate: Array = region.portal_near(player.global_position)
	if gate.is_empty():
		return
	switching = true
	load_region.call_deferred(String(gate[0]), active_id)


func load_region(destination: String, origin: String) -> void:
	var next_zone: Dictionary = world[destination]
	var arrival: Vector2 = Vector2(float(next_zone["spawn"]), Region.GROUND - 2.0)
	for gate: Array in next_zone["portals"]:
		if String(gate[0]) == origin:
			arrival.x = float(gate[1]) + float(gate[2]) * PORTAL_OFFSET
			break

	if is_instance_valid(region):
		$RegionSlot.remove_child(region)
		region.queue_free()

	region = Region.new()
	region.zone = next_zone
	region.world = world
	region.monster_table = monster_table
	$RegionSlot.add_child(region)
	active_id = destination

	camera.limit_right = int(next_zone["width"])
	player.enter_region(arrival, region)
	camera.reset_smoothing()
	camera.force_update_scroll()
	nearby_gate = []
	map_ui.show_portal("")
	map_ui.set_region(destination, region, player, camera)
	switching = false
