extends CharacterBody2D

enum MovementState { IDLE, WALK, JUMP, FALL, CLIMB }

const PLATFORM_LAYER: int = 2
const DROP_CLEARANCE: float = 56.0
const ENEMY_MASK: int = 1 << 3
const ATTACK_COOLDOWN: float = 0.36
const HURT_COOLDOWN: float = 1.2
const CharacterStats = preload("res://scenes/player/character_stats.gd")
const FieldEnemy = preload("res://scenes/enemies/field_enemy.gd")
const FloatingText = preload("res://scripts/components/floating_text.gd")

@export var speed: float = 310.0
@export var jump_speed: float = 630.0
@export var gravity: float = 1450.0
@export var climb_speed: float = 220.0

@onready var ladder_sensor: Area2D = $LadderSensor
@onready var sprite: AnimatedSprite2D = $Sprite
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


func _ready() -> void:
	spawn_point = global_position
	attack_shape.size = Vector2(90.0, 48.0)
	if profile != null:
		profile.leveled_up.connect(show_level_up)


func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hurt_cooldown = maxf(0.0, hurt_cooldown - delta)
	slash.visible = attack_cooldown > ATTACK_COOLDOWN - 0.14
	modulate.a = 0.56 if hurt_cooldown > 0.0 else 1.0

	update_movement(delta)

	if profile != null:
		var wants_attack: bool = Input.is_action_pressed(&"attack") or Input.is_action_just_pressed(&"attack")
		if state != MovementState.CLIMB and attack_cooldown == 0.0 and wants_attack:
			attack()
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


func attack() -> void:
	attack_cooldown = ATTACK_COOLDOWN
	slash.scale.x = facing_direction
	slash.show()

	# 每次揮擊只查詢一次目前面向的矩形範圍。
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	query.shape = attack_shape
	query.transform = Transform2D(0.0, global_position + Vector2(59.0 * facing_direction, -29.0))
	query.collision_mask = ENEMY_MASK

	var target: FieldEnemy
	var closest: float = INF
	var hits: Array[Dictionary] = get_world_2d().direct_space_state.intersect_shape(query)
	for hit: Dictionary in hits:
		var enemy: FieldEnemy = hit["collider"] as FieldEnemy
		if enemy == null or enemy.hp == 0:
			continue
		var distance: float = global_position.distance_squared_to(enemy.global_position)
		if distance < closest:
			target = enemy
			closest = distance

	if target == null:
		return
	var damage: int = profile.physical_damage(target.defense)
	var reward: int = target.receive_hit(damage, facing_direction)
	var feedback: String = "%d" % damage
	if reward > 0:
		feedback += "\n+%d EXP" % reward
		profile.add_exp(reward)
	show_floating_text(target.global_position, feedback, Color("#ffd58a"))


func update_sprite() -> void:
	sprite.flip_h = slash.scale.x < 0.0 if slash.visible else facing_direction < 0.0
	if slash.visible:
		sprite.play(&"attack")
	elif state == MovementState.WALK:
		sprite.play(&"run")
	elif state == MovementState.IDLE:
		sprite.play(&"idle")
	else:
		sprite.play(&"air")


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
