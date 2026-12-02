extends Node2D

const CharacterStats = preload("res://scenes/player/character_stats.gd")
const CharacterCreation = preload("res://scenes/ui/character_creation.gd")
const Gameplay = preload("res://scenes/maps/gameplay.tscn")
const GameplayController = preload("res://scenes/maps/gameplay.gd")
const Keyboard = preload("res://scripts/components/keyboard_bindings.gd")

@onready var creation: CharacterCreation = $CharacterCreation/Screen


func _ready() -> void:
	Keyboard.initialize()
	creation.character_created.connect(start_game)


func start_game(character_name: String, rolled: Array[int]) -> void:
	var world: GameplayController = Gameplay.instantiate() as GameplayController
	world.profile = CharacterStats.new(character_name, rolled)
	$Backdrop.queue_free()
	$CharacterCreation.hide()
	$CharacterCreation.queue_free()
	add_child(world)
