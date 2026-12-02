extends Node2D

const Enemy = preload("res://scenes/enemies/field_enemy.tscn")
const EnemyController = preload("res://scenes/enemies/field_enemy.gd")
const GROUND: float = 562.0
const HEIGHT: float = 720.0
const SOIL: Array[Color] = [
	Color("#5d493b"), Color("#443c38"), Color("#305756"),
	Color("#514d65"), Color("#303142"), Color("#542f36")
]
const EDGE: Array[Color] = [
	Color("#b7bd68"), Color("#7aa84a"), Color("#64aa83"),
	Color("#9d9a92"), Color("#777786"), Color("#d37f48")
]
const THEME = preload("res://assets/maple_ui.tres")
const NPC_FRAMES = preload("res://assets/characters/wayfarer_frames.tres")

var zone: Dictionary
var world: Dictionary
var monster_table: Dictionary
var region_width: float
var biome: int
var terrain: Array[Rect2] = []
var portal_positions: Array[Vector2] = []
var portal_art: Array[Polygon2D] = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	region_width = float(zone["width"])
	biome = int(zone["biome"])
	build_backdrop()
	add_surface(Rect2(0, GROUND, region_width, HEIGHT - GROUND), false)
	add_collision(Rect2(-36, -120, 36, HEIGHT + 120), 1)
	add_collision(Rect2(region_width, -120, 36, HEIGHT + 120), 1)
	for platform: Array in zone["platforms"]:
		var span: float = float(platform[2])
		add_surface(Rect2(float(platform[0]) - span * 0.5, float(platform[1]), span, 24), true)
	for ladder_index: float in zone["ladders"]:
		var ledge: Rect2 = terrain[int(ladder_index) + 1]
		add_ladder(ledge.get_center().x, ledge.position.y - 2.0)

	for gate: Array in zone["portals"]:
		add_portal(gate)
	if zone.has("merchant"):
		add_npc(float(zone["merchant"]), "補給商人", Color("#e8b47f"))
	if zone.has("mentor"):
		add_npc(float(zone["mentor"]), "轉職教官", Color.WHITE, String(zone["trainer"]))
	for spec: Array in zone["monsters"]:
		var mob: EnemyController = Enemy.instantiate() as EnemyController
		mob.position = Vector2(float(spec[1]), GROUND - 1.0)
		if spec.size() > 2:
			var ledge: Rect2 = terrain[int(spec[2]) + 1]
			mob.position.y = ledge.position.y - 1.0
			mob.patrol_distance = minf(mob.position.x - ledge.position.x,
				ledge.end.x - mob.position.x) - 25.0
			mob.collision_mask = 3
		mob.configure(monster_table[String(spec[0])])
		add_child(mob)


func add_npc(x: float, title: String, tint: Color, job: String = "") -> void:
	var npc: Node2D = Node2D.new()
	npc.position = Vector2(x, GROUND)
	add_child(npc)
	var sprite: Sprite2D = Sprite2D.new()
	if job.is_empty():
		sprite.texture = NPC_FRAMES.get_frame_texture(&"idle", 0)
		sprite.offset.y = -17.0
	else:
		sprite.texture = load("res://assets/characters/%s.png" % job) as Texture2D
		sprite.offset.y = -sprite.texture.get_height() * 0.5
	sprite.scale = Vector2(3.0, 3.0)
	sprite.modulate = tint
	npc.add_child(sprite)
	var nameplate: Label = Label.new()
	nameplate.theme = THEME
	nameplate.text = title
	nameplate.position = Vector2(-78, -107)
	nameplate.size.x = 156
	nameplate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nameplate.add_theme_color_override("font_outline_color", Color("#172630"))
	nameplate.add_theme_constant_override("outline_size", 7)
	npc.add_child(nameplate)


func service_near(point: Vector2) -> String:
	if absf(point.y - GROUND) > 52.0:
		return ""
	for service: String in ["merchant", "mentor"]:
		if zone.has(service) and absf(point.x - float(zone[service])) <= 66.0:
			return service
	return ""


func _draw() -> void:
	if terrain.is_empty():
		return
	var soil: Color = SOIL[biome]
	var edge: Color = EDGE[biome]
	for surface: Rect2 in terrain:
		draw_rect(surface, soil.darkened(0.30))
		draw_rect(Rect2(surface.position, Vector2(surface.size.x, surface.size.y - 5.0)), soil)
		draw_rect(Rect2(surface.position, Vector2(surface.size.x, 7.0)), edge)
		draw_rect(Rect2(surface.position, Vector2(surface.size.x, 2.0)), edge.lightened(0.24))
		for x: int in range(8, int(surface.size.x) - 8, 14):
			var px: float = surface.position.x + x
			var offset: int = int(posmod(x * 13 + int(surface.position.x), 10))
			draw_rect(Rect2(px, surface.position.y + 7.0, 6, 5 + offset), edge.darkened(0.37))
			if x % 3 == 0:
				draw_rect(Rect2(px + 3, surface.position.y + 16.0 + offset * 0.2, 7, 3), soil.lightened(0.15))
		if surface.size.y > 50.0:
			for x: int in range(14, int(surface.size.x) - 12, 34):
				var y: float = surface.position.y + 34.0 + posmod(x * 7, 100)
				draw_rect(Rect2(surface.position.x + x, y, 12, 5), soil.darkened(0.22))
				draw_rect(Rect2(surface.position.x + x + 3, y - 2.0, 5, 2), soil.lightened(0.12))


func build_backdrop() -> void:
	var far_layer: Parallax2D = Parallax2D.new()
	far_layer.z_index = -10
	far_layer.scroll_scale = Vector2(0.28, 1.0)
	add_child(far_layer)
	var art: Sprite2D = Sprite2D.new()
	art.centered = false
	var art_index: int = int(zone.get("art", biome))
	art.texture = load("res://assets/world/biome_%d.png" % art_index) as Texture2D
	var art_width: float = 1280.0 + (region_width - 1280.0) * 0.33
	art.scale = Vector2(art_width, GROUND + 24.0) / art.texture.get_size()
	far_layer.add_child(art)

	var silhouette: Parallax2D = Parallax2D.new()
	silhouette.z_index = -5
	silhouette.scroll_scale = Vector2(0.68, 1.0)
	add_child(silhouette)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(hash(zone["name"]))
	for x: int in range(20, int(region_width), 83):
		var tall: float = rng.randf_range(14.0, 88.0)
		var wide: float = rng.randf_range(28.0, 94.0)
		var plant: Polygon2D = Polygon2D.new()
		plant.position = Vector2(x, GROUND + 3)
		plant.polygon = PackedVector2Array([
			Vector2(-wide * 0.5, 0), Vector2(-wide * 0.44, -tall * 0.45),
			Vector2(-wide * 0.23, -tall * 0.45), Vector2(-wide * 0.08, -tall),
			Vector2(wide * 0.12, -tall * 0.84), Vector2(wide * 0.28, -tall * 0.54),
			Vector2(wide * 0.43, -tall * 0.54), Vector2(wide * 0.53, 0)
		])
		var tint: Color = EDGE[biome].darkened(rng.randf_range(0.40, 0.61))
		tint.a = 0.76
		plant.color = tint
		silhouette.add_child(plant)


func add_surface(rect: Rect2, one_way: bool) -> void:
	terrain.append(rect)
	add_collision(rect, 2 if one_way else 1, one_way)


func add_collision(rect: Rect2, layer: int, one_way: bool = false) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.collision_layer = layer
	body.collision_mask = 0
	body.position = rect.get_center()
	add_child(body)
	var collider: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = rect.size
	collider.shape = shape
	collider.one_way_collision = one_way
	body.add_child(collider)


func add_ladder(x: float, top_y: float) -> void:
	var ladder: Area2D = Area2D.new()
	ladder.position = Vector2(x, top_y)
	ladder.collision_layer = 32
	ladder.collision_mask = 0
	ladder.monitoring = false
	add_child(ladder)

	var height: float = GROUND - top_y
	var collider: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(32, height + 2.0)
	collider.shape = shape
	collider.position.y = height / 2.0
	ladder.add_child(collider)

	var top: Marker2D = Marker2D.new()
	top.name = "Top"
	ladder.add_child(top)
	var bottom: Marker2D = Marker2D.new()
	bottom.name = "Bottom"
	bottom.position.y = height
	ladder.add_child(bottom)

	var wood: Color = SOIL[biome].lerp(Color("#f9d298"), 0.65)
	make_rect(ladder, Rect2(-14, 0, 5, height), wood)
	make_rect(ladder, Rect2(9, 0, 5, height), wood)
	for y: int in range(13, int(height) - 6, 17):
		make_rect(ladder, Rect2(-9, y, 18, 5), wood.lightened(0.15))


func make_rect(parent: Node2D, rect: Rect2, fill: Color) -> void:
	var polygon: Polygon2D = Polygon2D.new()
	polygon.polygon = PackedVector2Array([
		rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)
	])
	polygon.color = fill
	parent.add_child(polygon)


func add_portal(spec: Array) -> void:
	var gate: Node2D = Node2D.new()
	gate.position = Vector2(float(spec[1]), GROUND)
	add_child(gate)
	portal_positions.append(gate.position)
	var frame: Polygon2D = Polygon2D.new()
	frame.polygon = PackedVector2Array([
		Vector2(-35, 0), Vector2(-35, -63), Vector2(-24, -83),
		Vector2(0, -99), Vector2(24, -83), Vector2(35, -63), Vector2(35, 0)
	])
	frame.color = Color("#233b46")
	gate.add_child(frame)
	var glow: Polygon2D = Polygon2D.new()
	glow.polygon = frame.polygon
	glow.scale = Vector2(0.74, 0.85)
	glow.color = Color("#62cfc9")
	gate.add_child(glow)
	portal_art.append(glow)
	make_rect(gate, Rect2(-41, -8, 82, 8), Color("#e0be77"))
	make_rect(gate, Rect2(-12, -35, 24, 4), Color("#f4e3a5"))
	make_rect(gate, Rect2(-8, -43, 16, 5), Color("#f4e3a5"))
	make_rect(gate, Rect2(-4, -49, 8, 6), Color("#f4e3a5"))

	var title: Label = Label.new()
	title.theme = THEME
	title.text = String(world[String(spec[0])]["name"])
	title.position = Vector2(-61, -130)
	title.size.x = 122
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_outline_color", Color("#16232d"))
	title.add_theme_constant_override("outline_size", 6)
	gate.add_child(title)


func portal_near(point: Vector2) -> Array:
	for index: int in range(portal_positions.size()):
		var nearby: Vector2 = point - portal_positions[index]
		if absf(nearby.x) <= 58.0 and absf(nearby.y) <= 52.0:
			return zone["portals"][index]
	return []


func highlight_portal(selected: Array) -> void:
	for index: int in range(portal_art.size()):
		var spec: Array = zone["portals"][index]
		portal_art[index].color = Color("#b2fce1") if spec == selected else Color("#62cfc9")
