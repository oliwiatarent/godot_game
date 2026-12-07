extends Resource
class_name GameStateData

@export var current_scene_path: String = "res://main.tscn"
@export var puzzle_flags: Dictionary = {}
@export var inventory: Array[String] = []

func to_dict() -> Dictionary:
	return {
		"current_scene_path": current_scene_path,
		"puzzle_flags": puzzle_flags.duplicate(true),
		"inventory": inventory.duplicate()
	}

func from_dict(data: Dictionary) -> void:
	current_scene_path = data.get("current_scene_path", "res://main.tscn")
	puzzle_flags = data.get("puzzle_flags", {}).duplicate(true)
	inventory.assign(data.get("inventory", []))
