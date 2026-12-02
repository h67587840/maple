extends Node2D

const CharacterStats = preload("res://scenes/player/character_stats.gd")
const Player = preload("res://scenes/player/player.gd")
const Region = preload("res://scenes/maps/region.gd")
const MapUI = preload("res://scenes/ui/exploration_map.gd")
const AdventureMenu = preload("res://scenes/ui/adventure_menu.gd")
const Loot = preload("res://scenes/maps/loot.gd")
const Keyboard = preload("res://scripts/components/keyboard_bindings.gd")
const MATERIALS: Array[String] = ["gel", "tooth", "tooth", "bone", "bone", "scale", "scale", "ash", "ash", "crest"]
const START_REGION: String = "windhaven"
const PORTAL_OFFSET: float = 88.0

var profile: CharacterStats
var world: Dictionary
var monster_table: Dictionary
var active_id: String
var region: Region
var nearby_gate: Array = []
var service: String
var switching: bool = false

@onready var player: Player = $Player
@onready var camera: Camera2D = $Player/Camera
@onready var map_ui: MapUI = $ExplorationMap
@onready var adventure_menu: AdventureMenu = $AdventureMenu


func _enter_tree() -> void:
	$Player.profile = profile
	$HUD.profile = profile
	$AdventureMenu.profile = profile


func _ready() -> void:
	world = JSON.parse_string(FileAccess.get_file_as_string("res://data/world.json"))
	monster_table = JSON.parse_string(FileAccess.get_file_as_string("res://data/monsters.json"))
	map_ui.configure(world)
	map_ui.portal_requested.connect(activate_portal)
	map_ui.travel_requested.connect(request_flight)
	map_ui.visibility_toggled.connect(func(open: bool) -> void: adventure_menu.utility_bar.visible = not open)
	adventure_menu.potion_requested.connect(use_potion)
	adventure_menu.bindings_changed.connect(refresh_shortcuts)
	player.enemy_defeated.connect(spawn_loot)
	load_region(START_REGION, "")


func _physics_process(_delta: float) -> void:
	if switching:
		return
	var gate: Array = region.portal_near(player.global_position)
	var near_service: String = region.service_near(player.global_position)
	if gate != nearby_gate or near_service != service:
		nearby_gate = gate
		service = near_service
		region.highlight_portal(gate)
		if not gate.is_empty():
			map_ui.show_portal(String(world[String(gate[0])]["name"]))
		else:
			var caption: String = ""
			if service == "merchant":
				caption = Keyboard.label_for(&"move_up") + "  補給商店"
			elif service == "mentor":
				caption = Keyboard.label_for(&"move_up") + "  轉職教官"
			map_ui.show_interaction(caption)

	if Input.is_action_just_pressed(&"move_up"):
		activate_portal()
	if Input.is_action_pressed(&"pickup") or Input.is_action_just_pressed(&"pickup"):
		pickup_nearby()
	if Input.is_action_just_pressed(&"potion_hp"):
		use_potion("hp_tea")
	if Input.is_action_just_pressed(&"potion_mp"):
		use_potion("mp_tea")


func refresh_shortcuts() -> void:
	map_ui.refresh_shortcut()
	$HUD.refresh_shortcut()
	# 下一次更新提示時，顯示新配置的互動按鍵。
	nearby_gate = []
	service = ""


func use_potion(id: String) -> void:
	if get_tree().paused or switching:
		return
	var result: String = profile.use_item(id)
	player.show_floating_text(player.global_position, result, Color("#dcf8bf"))


func request_flight(destination: String) -> void:
	if switching or destination == active_id or not world.has(destination):
		return
	switching = true
	load_region.call_deferred(destination, "", true)


func activate_portal() -> void:
	if switching or get_tree().paused:
		return
	var gate: Array = region.portal_near(player.global_position)
	if gate.is_empty():
		var local_service: String = region.service_near(player.global_position)
		var trainer: String = String(region.zone.get("trainer", ""))
		if local_service == "merchant":
			adventure_menu.open("buy", trainer)
		elif local_service == "mentor":
			adventure_menu.open("mentor", trainer)
		return
	switching = true
	load_region.call_deferred(String(gate[0]), active_id)


func load_region(destination: String, origin: String, flight: bool = false) -> void:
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
	if flight:
		player.hurt_cooldown = 0.9
		player.show_floating_text(arrival, "抵達" + String(next_zone["name"]), Color("#ffe2a1"))
	camera.reset_smoothing()
	camera.force_update_scroll()
	nearby_gate = []
	service = ""
	map_ui.show_portal("")
	map_ui.set_region(destination, region, player, camera)
	switching = false


func spawn_loot(sprite_id: int, where: Vector2) -> void:
	var material: String = MATERIALS[sprite_id]
	add_loot(material, where, -9.0)
	if randf() < 0.28:
		var bonus: String = ["hp_tea", "mp_tea", "wood_sword", "cloth_coat"].pick_random()
		add_loot(bonus, where, 16.0)


func add_loot(id: String, where: Vector2, offset: float) -> void:
	var drop: Loot = Loot.new()
	drop.item = id
	drop.position = where + Vector2(offset, -20.0)
	region.add_child(drop)
	var land_y: float = Region.GROUND - 3.0
	for ledge: Rect2 in region.terrain:
		if drop.position.x >= ledge.position.x and drop.position.x <= ledge.end.x and ledge.position.y >= where.y - 4.0:
			land_y = minf(land_y, ledge.position.y - 3.0)
	var fall: Tween = drop.create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	fall.tween_property(drop, "position:y", land_y, 0.43)


func pickup_nearby() -> void:
	for node: Node in get_tree().get_nodes_in_group(&"field_loot"):
		var drop: Loot = node as Loot
		if drop.get_parent() != region or drop.is_queued_for_deletion():
			continue
		var offset: Vector2 = drop.global_position - player.global_position
		if absf(offset.x) <= 100.0 and absf(offset.y) <= 62.0:
			profile.receive_item(drop.item)
			player.show_floating_text(player.global_position, String(profile.items[drop.item]["name"]), Color("#ffe5a7"))
			drop.queue_free()
