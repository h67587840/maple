extends Node2D

const CharacterStats = preload("res://scenes/player/character_stats.gd")
const GreenSlime = preload("res://scenes/enemies/green_slime.gd")

var profile: CharacterStats


func _enter_tree() -> void:
	var monster_data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/monsters.json")
	)
	for monster: Node in $Monsters.get_children():
		var slime: GreenSlime = monster as GreenSlime
		slime.configure(monster_data["green_slime"])
	$Player.profile = profile
	$HUD.profile = profile
