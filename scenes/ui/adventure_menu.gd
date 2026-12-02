extends CanvasLayer

const Profile = preload("res://scenes/player/character_stats.gd")
const THEME = preload("res://assets/maple_ui.tres")
const COMMON_STOCK: Array[String] = ["hp_tea", "mp_tea", "wood_sword", "steel_sword", "cloth_coat", "ridge_coat", "darts"]

var profile: Profile
var overlay: Control
var heading: Label
var summary: Label
var message: Label
var tabs: HBoxContainer
var rows: VBoxContainer
var scroll: ScrollContainer
var mode: String
var mentor: String
var shop: String


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	var layout: Control = Control.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.theme = THEME
	add_child(layout)

	var open_bag: Button = make_button("背包 B", func() -> void: open("bag"))
	open_bag.position = Vector2(20, 20)
	open_bag.custom_minimum_size = Vector2(118, 46)
	layout.add_child(open_bag)

	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_child(overlay)
	overlay.hide()
	var shade: ColorRect = ColorRect.new()
	shade.color = Color("#081522cf")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(836, 564)
	center.add_child(card)
	var body: VBoxContainer = VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	card.add_child(body)
	var header: HBoxContainer = HBoxContainer.new()
	body.add_child(header)
	heading = make_label("", 28)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	header.add_child(make_button("關閉", close))
	summary = make_label("", 18)
	body.add_child(summary)
	tabs = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	body.add_child(tabs)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	rows = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 7)
	scroll.add_child(rows)
	message = make_label("", 18)
	message.custom_minimum_size.y = 31
	message.add_theme_color_override("font_color", Color("#ffdb96"))
	body.add_child(message)


func make_label(caption: String, font_size: int) -> Label:
	var label: Label = Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func make_button(caption: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(84, 43)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	return button


func open(requested: String, job: String = "") -> void:
	if get_tree().paused:
		return
	mentor = job if requested == "mentor" else ""
	shop = job if requested == "buy" else ""
	overlay.show()
	get_tree().paused = true
	for child: Node in tabs.get_children():
		tabs.remove_child(child)
		child.queue_free()
	if requested == "buy":
		tabs.add_child(make_button("買進", choose.bind("buy")))
		tabs.add_child(make_button("賣出", choose.bind("sell")))
	elif requested != "mentor":
		tabs.add_child(make_button("背包", choose.bind("bag")))
		tabs.add_child(make_button("技能", choose.bind("skills")))
	choose(requested)


func close() -> void:
	if not overlay.visible:
		return
	overlay.hide()
	get_tree().paused = false


func _exit_tree() -> void:
	if is_instance_valid(overlay) and overlay.visible:
		get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_inventory"):
		if overlay.visible:
			close()
		else:
			open("bag")
		get_viewport().set_input_as_handled()
	elif overlay.visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func choose(tab: String) -> void:
	mode = tab
	message.text = ""
	render()
	scroll.scroll_vertical = 0


func perform(action: Callable) -> void:
	message.text = String(action.call())
	render()


func render() -> void:
	summary.text = "%s   ·   金幣 %d   ·   SP %d   ·   飛鏢 %d" % [profile.job_name(), profile.money, profile.sp, profile.ammo]
	for child: Node in rows.get_children():
		rows.remove_child(child)
		child.queue_free()

	match mode:
		"buy":
			heading.text = "補給商店　／　買進"
			for id: String in COMMON_STOCK:
				add_stock(id)
			if not shop.is_empty():
				add_stock(String(profile.jobs[shop]["weapon"]))
		"sell":
			heading.text = "補給商店　／　賣出"
			for id: String in profile.bag:
				var item: Dictionary = profile.items[id]
				add_row("%s ×%d　·　售價 %d 金幣" % [item["name"], profile.count_of(id), int(item["sell"])],
					"賣出", profile.sell.bind(id), not profile.can_sell(id))
		"skills":
			heading.text = "技能配點"
			for slot: int in range(2):
				var skill: Array = profile.skill_at(slot)
				var effect: String = "最多 %d 體　·　射程 %d" % [int(skill[4]), int(skill[3])]
				if skill.size() > 6:
					effect = "恢復生命" if skill[6] == "heal" else "短時間免受接觸傷害"
				var shortcut: String = "X" if slot == 0 else "C"
				add_row("%s　%s　Lv. %d／5\nMP %d　·　%s" % [shortcut, skill[0], profile.skill_rank(slot), int(skill[1]), effect],
					"+1 SP", profile.learn.bind(slot), profile.sp == 0 or profile.skill_rank(slot) >= Profile.SKILL_CAP)
			rows.add_child(make_label("對應手機「技能1／2」。攻擊系職業技能需要裝備職業武器。", 17))
		"mentor":
			heading.text = "%s轉職教官" % profile.jobs[mentor]["name"]
			add_row("轉職門檻　" + profile.advancement_requirement(mentor),
				"確認轉職", profile.advance.bind(mentor), profile.job != "novice")
			rows.add_child(make_label("一轉會贈送職業武器，補滿 HP／MP，並退回初心者已投入的 SP。", 19))
		_:
			heading.text = "背包與裝備"
			for id: String in profile.bag:
				var item: Dictionary = profile.items[id]
				var equipped: bool = id in profile.gear.values()
				var option: String = "喝下" if item["type"] == "potion" else "卸下" if equipped else "裝備"
				var qty: String = "已裝備" if equipped else "×%d" % profile.count_of(id)
				var description: String = "%s　%s　%s" % [item["name"], qty, item_note(item)]
				if item["type"] == "loot":
					rows.add_child(make_label(description + "　·　可出售", 19))
				else:
					add_row(description, option, profile.use_item.bind(id))
	if rows.get_child_count() == 0:
		rows.add_child(make_label("背包目前沒有物品。", 19))


func add_stock(id: String) -> void:
	var item: Dictionary = profile.items[id]
	add_row("%s　%s　·　%d 金幣" % [item["name"], item_note(item), int(item["price"])],
		"購入", profile.buy.bind(id), profile.money < int(item["price"]))


func item_note(item: Dictionary) -> String:
	var requirements: String = "　" + String(profile.jobs[item["job"]]["name"]) if item.has("job") else ""
	if item.has("attack"):
		return "攻擊 +%d%s" % [int(item["attack"]), requirements]
	if item.has("defense"):
		return "防禦 +%d" % int(item["defense"])
	if item.has("hp"):
		return "HP +%d" % int(item["hp"])
	if item.has("mp"):
		return "MP +%d" % int(item["mp"])
	return ""


func add_row(content: String, caption: String, action: Callable, disabled: bool = false) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	var label: Label = make_label(content, 19)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	var button: Button = make_button(caption, perform.bind(action))
	button.disabled = disabled
	row.add_child(button)
	rows.add_child(row)
