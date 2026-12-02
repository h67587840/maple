extends CharacterBody2D

const ENEMY_LAYER: int = 4

@export var patrol_distance: float = 90.0
@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Art
@onready var health_fill: Polygon2D = $Visual/Readout/HealthFill
@onready var monster_name: Label = $Visual/Readout/Name

var max_hp: int
var hp: int
var exp_reward: int
var attack_power: int
var defense: int
var move_speed: float
var respawn_seconds: float
var display_name: String
var sprite_id: int
var body_size: Vector2
var hover_height: float

var spawn_point: Vector2
var patrol_direction: float = 1.0
var knockback_speed: float = 0.0
var animation_time: float = 0.0


func configure(config: Dictionary) -> void:
	display_name = String(config["name"])
	max_hp = int(config["max_hp"])
	hp = max_hp
	exp_reward = int(config["exp"])
	attack_power = int(config["atk"])
	defense = int(config["def"])
	move_speed = float(config["move_speed"])
	respawn_seconds = float(config["respawn_seconds"])
	sprite_id = int(config["sprite"])
	body_size = Vector2(float(config["body"][0]), float(config["body"][1])) * 1.25
	hover_height = float(config["hover"])


func _ready() -> void:
	spawn_point = global_position
	monster_name.text = display_name
	sprite.texture = load("res://assets/world/foe_%02d.png" % sprite_id) as Texture2D
	sprite.scale = Vector2(0.65, 0.65)
	sprite.offset.y = -sprite.texture.get_height() * 0.5
	$Visual/Readout.position.y = -sprite.texture.get_height() * sprite.scale.y - 5.0
	var collider: CollisionShape2D = $CollisionShape2D
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = body_size
	collider.shape = shape
	collider.position.y = -body_size.y / 2.0


func _physics_process(delta: float) -> void:
	animation_time = fmod(animation_time + delta * 8.0, TAU)
	if hover_height > 0.0:
		var height: float = spawn_point.y - hover_height + sin(animation_time) * 8.0
		velocity.y = (height - global_position.y) * 8.0
	else:
		velocity.y += 1450.0 * delta
	if not is_zero_approx(knockback_speed):
		velocity.x = knockback_speed
		knockback_speed = move_toward(knockback_speed, 0.0, 850.0 * delta)
	else:
		var offset: float = global_position.x - spawn_point.x
		if absf(offset) >= patrol_distance:
			patrol_direction = -signf(offset)
		velocity.x = patrol_direction * move_speed

	sprite.flip_h = patrol_direction < 0.0
	sprite.position.y = -roundf(absf(sin(animation_time)) * 3.0)
	move_and_slide()
	if is_on_wall():
		knockback_speed = 0.0
		patrol_direction *= -1.0


func receive_hit(damage: int, direction: float) -> int:
	if hp == 0:
		return 0
	hp = maxi(0, hp - damage)
	health_fill.scale.x = float(hp) / max_hp
	if hp > 0:
		knockback_speed = direction * 260.0
		velocity.y = -110.0
		return 0

	set_physics_process(false)
	set_collision_layer_value(ENEMY_LAYER, false)
	var death: Tween = create_tween().set_parallel()
	death.tween_property(visual, "scale", Vector2(1.15, 0.20), 0.25)
	death.tween_property(visual, "modulate:a", 0.0, 0.25)
	death.chain().tween_callback(hide)
	death.chain().tween_interval(respawn_seconds)
	death.chain().tween_callback(respawn)
	return exp_reward


func respawn() -> void:
	global_position = spawn_point
	velocity = Vector2.ZERO
	knockback_speed = 0.0
	patrol_direction = 1.0
	hp = max_hp
	health_fill.scale.x = 1.0
	visual.scale = Vector2.ONE
	visual.modulate.a = 1.0
	show()
	set_collision_layer_value(ENEMY_LAYER, true)
	set_physics_process(true)
