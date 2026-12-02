extends Control

signal character_created(character_name: String, rolled: Array[int])

const CharacterStats = preload("res://scenes/player/character_stats.gd")

@onready var name_input: LineEdit = %CharacterName
@onready var roll_button: Button = %Roll
@onready var start_button: Button = %Start
@onready var value_labels: Array[Label] = [%Strength, %Dexterity, %Intelligence, %Luck]

var rolled: Array[int]


func _ready() -> void:
	roll_button.pressed.connect(roll_dice)
	start_button.pressed.connect(submit)
	name_input.text_changed.connect(update_name_state)
	name_input.text_submitted.connect(func(_name: String) -> void: submit())
	roll_dice()
	update_name_state(name_input.text)


func roll_dice() -> void:
	rolled = CharacterStats.roll_attributes()
	for index: int in range(value_labels.size()):
		value_labels[index].text = str(rolled[index])


func update_name_state(new_text: String) -> void:
	start_button.disabled = new_text.strip_edges().is_empty()


func submit() -> void:
	if start_button.disabled:
		return
	start_button.disabled = true
	name_input.release_focus()
	character_created.emit(name_input.text.strip_edges(), rolled)
