extends CanvasLayer

const CharacterStats = preload("res://scenes/player/character_stats.gd")
const Keyboard = preload("res://scripts/components/keyboard_bindings.gd")

var profile: CharacterStats

@onready var stats_panel: PanelContainer = %StatsPanel
@onready var stats_toggle: Button = %StatsToggle
@onready var values: Array[Label] = [%Strength, %Dexterity, %Intelligence, %Luck]
@onready var increase_buttons: Array[Button] = [%AddStrength, %AddDexterity, %AddIntelligence, %AddLuck]


func _ready() -> void:
	if profile == null:
		hide()
		set_process_unhandled_input(false)
		return

	stats_toggle.pressed.connect(toggle_stats)
	refresh_shortcut()
	for index: int in range(increase_buttons.size()):
		increase_buttons[index].pressed.connect(profile.allocate_ap.bind(index))
	profile.changed.connect(refresh)
	refresh()


func refresh_shortcut() -> void:
	stats_toggle.tooltip_text = "開關能力值（%s）" % Keyboard.label_for(&"toggle_stats")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_stats"):
		toggle_stats()
		get_viewport().set_input_as_handled()


func toggle_stats() -> void:
	stats_panel.visible = not stats_panel.visible
	stats_toggle.text = "關閉能力值" if stats_panel.visible else "能力值"


func refresh() -> void:
	%Identity.text = "Lv. %d  %s · %s" % [profile.level, profile.character_name, profile.job_name()]
	%Points.text = "可分配 AP  %d       技能 SP  %d" % [profile.ap, profile.sp]
	for index: int in range(values.size()):
		values[index].text = str(profile.attributes[index])
		increase_buttons[index].disabled = profile.ap == 0

	update_meter(%Health, %HealthText, "HP", profile.hp, profile.max_hp())
	update_meter(%Mana, %ManaText, "MP", profile.mp, profile.max_mp())
	update_meter(%Experience, %ExperienceText, "EXP", profile.exp, profile.required_exp())


func update_meter(bar: ProgressBar, readout: Label, caption: String, current: int, maximum: int) -> void:
	bar.max_value = maximum
	bar.value = current
	readout.text = "%s  %d / %d" % [caption, current, maximum]
