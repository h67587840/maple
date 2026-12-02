extends CanvasLayer

const BUTTON_SIZE: Vector2 = Vector2(84, 84)
const NORMAL_COLOR: Color = Color(0.08, 0.15, 0.21, 0.92)
const PRESSED_COLOR: Color = Color(0.25, 0.45, 0.46, 0.98)

@export var show_on_desktop: bool = false

@onready var left_controls: Control = $Layout/Left
@onready var right_controls: Control = $Layout/Right


func _ready() -> void:
	var preview_controls: bool = "--show-touch-controls" in OS.get_cmdline_user_args()
	if not show_on_desktop and not preview_controls and not DisplayServer.is_touchscreen_available():
		hide()
		return

	add_control(left_controls, &"move_left", "←", Vector2(0, -84))
	add_control(left_controls, &"move_right", "→", Vector2(188, -84))
	add_control(left_controls, &"move_up", "↑", Vector2(94, -178))
	add_control(left_controls, &"move_down", "↓", Vector2(94, -84))
	add_control(right_controls, &"jump", "跳躍", Vector2(-84, -84))
	add_control(right_controls, &"attack", "攻擊", Vector2(-178, -84))
	add_control(right_controls, &"pickup", "撿取", Vector2(-272, -84))
	add_control(right_controls, &"skill_1", "技能1", Vector2(-84, -178))
	add_control(right_controls, &"skill_2", "技能2", Vector2(-178, -178))


func add_control(anchor: Control, action_name: StringName, caption: String, offset: Vector2) -> void:
	var button: TouchScreenButton = TouchScreenButton.new()
	button.name = action_name
	button.action = action_name
	button.position = offset
	var touch_shape: RectangleShape2D = RectangleShape2D.new()
	touch_shape.size = BUTTON_SIZE
	button.shape = touch_shape
	anchor.add_child(button)

	var background: ColorRect = ColorRect.new()
	background.position = -BUTTON_SIZE * 0.5
	background.size = BUTTON_SIZE
	background.color = NORMAL_COLOR
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 命中範圍以按鍵原點為中心，顯示也使用相同座標。
	button.add_child(background)
	button.position += BUTTON_SIZE * 0.5

	var label: Label = Label.new()
	label.add_theme_font_override("font", anchor.get_theme_font("font", &"Label"))
	label.text = caption
	label.size = BUTTON_SIZE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 26)
	background.add_child(label)

	button.pressed.connect(func() -> void: background.color = PRESSED_COLOR)
	button.released.connect(func() -> void: background.color = NORMAL_COLOR)
