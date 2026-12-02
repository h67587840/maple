extends CharacterBody2D

signal enemy_defeated(sprite_id: int, location: Vector2)

enum MovementState { IDLE, WALK, JUMP, FALL, CLIMB }

const PLATFORM_LAYER: int = 2
const DROP_CLEARANCE: float = 70.0
const ENEMY_MASK: int = 1 << 3
const ATTACK_COOLDOWN: float = 0.36
const HURT_COOLDOWN: float = 1.2
const CharacterStats = preload("res://scenes/player/character_stats.gd")
const FieldEnemy = preload("res://scenes/enemies/field_enemy.gd")
const FloatingText = preload("res://scripts/components/floating_text.gd")
const RANGED_TRAIL: Array[Vector2] = [
	Vector2(15, -35), Vector2(73, -43), Vector2(104, -35),
	Vector2(73, -27), Vector2(37, -30)
]

@export var speed: float = 310.0
@export var jump_speed: float = 630.0
@export var gravity: float = 1450.0
@export var climb_speed: float = 220.0

@onready var ladder_sensor: Area2D = $LadderSensor
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var class_sprite: Sprite2D = $ClassArt
@onready var contact_sensor: Area2D = $ContactSensor
@onready var slash: Polygon2D = $Slash

var profile: CharacterStats
var state: MovementState = MovementState.IDLE
var ladder: Area2D
var dropped_platform: PhysicsBody2D
var drop_clear_y: float
var facing_direction: float = 1.0
var spawn_point: Vector2
var feedback_layer: Node2D
var attack_shape: RectangleShape2D = RectangleShape2D.new()
var attack_cooldown: float = 0.0
var hurt_cooldown: float = 0.0
var slash_active: bool = false
var displayed_job: String = "novice"
var slash_shape: PackedVector2Array


func _ready() -> void:
	spawn_point = global_position
	slash_shape = slash.polygon
	attack_shape.size = Vector2(108.0, 60.0)
	if profile != null:
		profile.leveled_up.connect(show_level_up)
		profile.changed.connect(refresh_class_sprite)
		refresh_class_sprite()


func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hurt_cooldown = maxf(0.0, hurt_cooldown - delta)
	slash.visible = slash_active and attack_cooldown > ATTACK_COOLDOWN - 0.14
	modulate.a = 0.56 if hurt_cooldown > 0.0 else 1.0

	update_movement(delta)

	if profile != null:
		var wants_attack: bool = Input.is_action_pressed(&"attack") or Input.is_action_just_pressed(&"attack")
		if state != MovementState.CLIMB and attack_cooldown == 0.0:
			if Input.is_action_just_pressed(&"skill_1"):
				cast_skill(0)
			elif Input.is_action_just_pressed(&"skill_2"):
				cast_skill(1)
			elif wants_attack:
				normal_attack()
		if hurt_cooldown == 0.0:
			check_contact_damage()
	update_sprite()


func update_movement(delta: float) -> void:
	if is_instance_valid(dropped_platform) and global_position.y >= drop_clear_y:
		remove_collision_exception_with(dropped_platform)
		dropped_platform = null

	var direction: float = Input.get_axis(&"move_left", &"move_right")
	var vertical: float = Input.get_axis(&"move_up", &"move_down")
	var wants_jump: bool = Input.is_action_just_pressed(&"jump")

	if state == MovementState.CLIMB:
		if not wants_jump and is_instance_valid(ladder):
			climb(vertical, delta)
			return
		stop_climbing()
		if wants_jump:
			velocity.y = -jump_speed

	if not wants_jump and not is_zero_approx(vertical) and start_climbing(vertical):
		climb(vertical, delta)
		return

	velocity.x = direction * speed
	if not is_zero_approx(direction):
		facing_direction = signf(direction)

	velocity.y += gravity * delta
	if wants_jump and is_on_floor():
		if vertical <= 0.0 or not drop_through_platform():
			velocity.y = -jump_speed

	move_and_slide()
	if is_on_floor():
		state = MovementState.IDLE if is_zero_approx(direction) else MovementState.WALK
	else:
		state = MovementState.JUMP if velocity.y < 0.0 else MovementState.FALL


func normal_attack() -> void:
	var reach: float = 126.0
	var shade: Color = Color("#ffd58a")
	var equipped: String = String(profile.gear["weapon"])
	var equipped_class: String = String(profile.items.get(equipped, {}).get("job", ""))
	if equipped_class == profile.job:
		match profile.job:
			"mage":
				reach = 207.0
				shade = Color("#b3eaff")
			"archer":
				reach = 275.0
				shade = Color("#c9e89b")
			"rogue":
				if profile.ammo > 0:
					profile.ammo -= 1
					profile.changed.emit()
					reach = 239.0
					shade = Color("#d0bbff")
	attack(reach, 1.0, 1, shade)


func cast_skill(slot: int) -> void:
	var failure: String = profile.spend_for_skill(slot)
	var skill: Array = profile.skill_at(slot)
	var tint: Color = Color(String(skill[5]))
	if not failure.is_empty():
		show_floating_text(global_position, failure, Color("#ffc3a7"))
		return
	var rank: int = profile.skill_rank(slot)
	if skill.size() > 6:
		attack_cooldown = ATTACK_COOLDOWN
		slash_active = false
		if skill[6] == "heal":
			profile.hp = mini(profile.max_hp(), profile.hp + 16 + rank * 9)
			profile.changed.emit()
		else:
			hurt_cooldown = maxf(hurt_cooldown, 1.8 + rank * 0.8)
	else:
		attack(float(skill[3]), float(skill[2]) + (rank - 1) * 0.19, int(skill[4]), tint)
	show_floating_text(global_position, String(skill[0]), tint)


func attack(reach: float, multiplier: float, target_count: int, tint: Color) -> void:
	attack_cooldown = ATTACK_COOLDOWN
	slash_active = true
	slash.polygon = slash_shape if reach < 180.0 else PackedVector2Array(RANGED_TRAIL)
	slash.scale = Vector2(facing_direction * reach / 104.0, 1.25 if reach < 180.0 else 0.55)
	slash.position.y = -8.0 if reach < 180.0 else -20.0
	slash.color = tint
	slash.show()

	# 每次揮擊只查詢一次目前面向的矩形範圍。
	attack_shape.size.x = reach - 12.0
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	query.shape = attack_shape
	query.transform = Transform2D(0.0, global_position + Vector2((reach + 12.0) * 0.5 * facing_direction, -36.0))
	query.collision_mask = ENEMY_MASK

	var targets: Array[FieldEnemy] = []
	var hits: Array[Dictionary] = get_world_2d().direct_space_state.intersect_shape(query)
	for hit: Dictionary in hits:
		var enemy: FieldEnemy = hit["collider"] as FieldEnemy
		if enemy != null and enemy.hp > 0:
			targets.append(enemy)
	targets.sort_custom(func(a: FieldEnemy, b: FieldEnemy) -> bool:
		return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position)
	)
	for target: FieldEnemy in targets.slice(0, target_count):
		var damage: int = profile.physical_damage(target.defense, multiplier)
		var reward: int = target.receive_hit(damage, facing_direction)
		var feedback: String = str(damage)
		if reward > 0:
			feedback += "\n+%d EXP" % reward
			profile.add_exp(reward)
			enemy_defeated.emit(target.sprite_id, target.global_position)
		show_floating_text(target.global_position, feedback, tint)


func update_sprite() -> void:
	sprite.flip_h = slash.scale.x < 0.0 if slash.visible else facing_direction < 0.0
	if class_sprite.visible:
		class_sprite.flip_h = sprite.flip_h
		class_sprite.position.y = -roundf(absf(sin(global_position.x * 0.044)) * 4.0) if state == MovementState.WALK else 0.0
		class_sprite.rotation = 0.10 * facing_direction if slash.visible else 0.0
		return
	if slash.visible:
		sprite.play(&"attack")
	elif state == MovementState.WALK:
		sprite.play(&"run")
	elif state == MovementState.IDLE:
		sprite.play(&"idle")
	else:
		sprite.play(&"air")


func refresh_class_sprite() -> void:
	if displayed_job == profile.job:
		return
	displayed_job = profile.job
	class_sprite.texture = load("res://assets/characters/%s.png" % displayed_job) as Texture2D
	class_sprite.offset.y = -class_sprite.texture.get_height() / 2.0
	class_sprite.show()
	sprite.hide()


func check_contact_damage() -> void:
	for body: Node2D in contact_sensor.get_overlapping_bodies():
		var enemy: FieldEnemy = body as FieldEnemy
		if enemy == null or enemy.hp == 0:
			continue
		hurt_cooldown = HURT_COOLDOWN
		profile.take_contact_damage(enemy.attack_power)
		if profile.hp == 0:
			respawn()
		return


func respawn() -> void:
	return_to_spawn()
	profile.restore_vitals()


func enter_region(arrival: Vector2, region: Node2D) -> void:
	spawn_point = arrival
	feedback_layer = region
	attack_cooldown = 0.0
	hurt_cooldown = 0.0
	return_to_spawn()


func return_to_spawn() -> void:
	stop_climbing()
	if is_instance_valid(dropped_platform):
		remove_collision_exception_with(dropped_platform)
		dropped_platform = null
	global_position = spawn_point


func show_level_up(new_level: int) -> void:
	show_floating_text(global_position, "LEVEL UP!  Lv. %d" % new_level, Color("#b8f3a0"))


func show_floating_text(origin: Vector2, message: String, tint: Color) -> void:
	var feedback: FloatingText = FloatingText.new()
	var layer: Node = feedback_layer if is_instance_valid(feedback_layer) else get_parent()
	layer.add_child(feedback)
	feedback.size.x = 176.0
	feedback.global_position = origin + Vector2(-88.0, -111.0)
	feedback.play(message, tint)


func drop_through_platform() -> bool:
	for index: int in range(get_slide_collision_count()):
		var contact: KinematicCollision2D = get_slide_collision(index)
		var body: PhysicsBody2D = contact.get_collider() as PhysicsBody2D
		if contact.get_normal().dot(Vector2.UP) < 0.7 or body == null:
			continue
		if not body.get_collision_layer_value(PLATFORM_LAYER):
			continue

		# 只忽略腳下的平台，下面的平台仍能接住玩家。
		if is_instance_valid(dropped_platform):
			remove_collision_exception_with(dropped_platform)
		dropped_platform = body
		drop_clear_y = contact.get_position().y + DROP_CLEARANCE
		add_collision_exception_with(body)
		velocity.y = 130.0
		return true
	return false


func start_climbing(vertical: float) -> bool:
	for candidate: Area2D in ladder_sensor.get_overlapping_areas():
		var top: Marker2D = candidate.get_node_or_null("Top") as Marker2D
		var bottom: Marker2D = candidate.get_node_or_null("Bottom") as Marker2D
		if top == null or bottom == null:
			continue
		if vertical < 0.0 and global_position.y <= top.global_position.y + 3.0:
			continue
		if vertical > 0.0 and global_position.y >= bottom.global_position.y - 1.0:
			continue
		var alignment: Vector2 = Vector2(top.global_position.x - global_position.x, 0.0)
		if test_move(global_transform, alignment):
			continue

		global_position.x = top.global_position.x
		ladder = candidate
		state = MovementState.CLIMB
		set_collision_mask_value(PLATFORM_LAYER, false)
		return true
	return false


func climb(vertical: float, delta: float) -> void:
	var top: Marker2D = ladder.get_node("Top") as Marker2D
	var bottom: Marker2D = ladder.get_node("Bottom") as Marker2D
	# 攀爬時停用單向平台碰撞，到達上下端後恢復。
	var target_y: float = clampf(
		global_position.y + vertical * climb_speed * delta,
		top.global_position.y,
		bottom.global_position.y
	)
	velocity = Vector2(0.0, (target_y - global_position.y) / delta)
	move_and_slide()
	if (vertical < 0.0 and global_position.y <= top.global_position.y + 0.01) or (
		vertical > 0.0 and (global_position.y >= bottom.global_position.y - 0.01 or is_on_floor())
	):
		stop_climbing()


func stop_climbing() -> void:
	ladder = null
	velocity = Vector2.ZERO
	set_collision_mask_value(PLATFORM_LAYER, true)
	state = MovementState.FALL
