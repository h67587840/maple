extends Label

const THEME = preload("res://assets/maple_ui.tres")


func play(message: String, tint: Color) -> void:
	text = message
	theme = THEME
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 2
	add_theme_color_override("font_color", tint)
	add_theme_color_override("font_outline_color", Color("#14252a"))
	add_theme_constant_override("outline_size", 6)
	add_theme_font_size_override("font_size", 24)

	var rise: Tween = create_tween().set_parallel()
	rise.tween_property(self, "position:y", position.y - 42.0, 0.68)
	rise.tween_property(self, "modulate:a", 0.0, 0.36).set_delay(0.32)
	rise.chain().tween_callback(queue_free)
