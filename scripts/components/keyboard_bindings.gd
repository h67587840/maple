extends RefCounted

const LABELS: Dictionary = {
	&"move_left": "向左移動", &"move_right": "向右移動",
	&"move_up": "攀爬／進入傳送門／互動", &"move_down": "向下／單向平台下跳",
	&"jump": "跳躍", &"attack": "普通攻擊", &"pickup": "撿取",
	&"skill_1": "技能欄 1", &"skill_2": "技能欄 2",
	&"potion_hp": "使用 HP 藥水", &"potion_mp": "使用 MP 藥水",
	&"toggle_inventory": "背包／設定", &"toggle_stats": "能力值", &"toggle_world_map": "大地圖"
}

static var settings_path: String = "user://keyboard.cfg"
static var defaults: Dictionary
static var overrides: Dictionary


static func initialize() -> void:
	if defaults.is_empty():
		for action: StringName in LABELS:
			defaults[action] = InputMap.action_get_events(action)
	var config: ConfigFile = ConfigFile.new()
	overrides.clear()
	if config.load(settings_path) == OK:
		for action: StringName in LABELS:
			var candidate: int = int(config.get_value("keyboard", action, KEY_NONE))
			if candidate > KEY_NONE and candidate != KEY_ESCAPE:
				overrides[action] = candidate
	apply()


static func apply() -> void:
	for action: StringName in LABELS:
		Input.action_release(action)
		InputMap.action_erase_events(action)
		if overrides.has(action):
			var event: InputEventKey = InputEventKey.new()
			event.physical_keycode = int(overrides[action]) as Key
			InputMap.action_add_event(action, event)
		else:
			for event: InputEvent in defaults[action]:
				InputMap.action_add_event(action, event)


static func assign(action: StringName, key: Key) -> String:
	if not LABELS.has(action) or key == KEY_NONE or key == KEY_ESCAPE:
		return "Esc 保留供取消與關閉視窗。請選其他按鍵。"
	for other: StringName in LABELS:
		if other == action:
			continue
		for binding: InputEvent in InputMap.action_get_events(other):
			if binding is InputEventKey and binding.physical_keycode == key:
				return "%s 已用於「%s」，請換一個鍵。" % [key_name(key), LABELS[other]]
	var proposed: Dictionary = overrides.duplicate()
	proposed[action] = int(key)
	if not save(proposed):
		return "鍵位無法儲存。請確認遊戲有儲存權限。"
	return "已將「%s」設為 %s。" % [LABELS[action], key_name(key)]


static func reset() -> String:
	return "已恢復所有預設鍵位。" if save({}) else "鍵位無法儲存。"


static func save(proposed: Dictionary) -> bool:
	var config: ConfigFile = ConfigFile.new()
	for action: StringName in proposed:
		config.set_value("keyboard", action, proposed[action])
	if config.save(settings_path) != OK:
		return false
	overrides = proposed
	apply()
	return true


static func label_for(action: StringName) -> String:
	var names: PackedStringArray = []
	for binding: InputEvent in InputMap.action_get_events(action):
		if binding is InputEventKey:
			names.append(key_name(binding.physical_keycode))
	return "／".join(names)


static func key_name(physical: Key) -> String:
	return OS.get_keycode_string(physical)
