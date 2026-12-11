extends Resource
class_name GameStateData

@export var current_scene_path: String = "res://main.tscn"
@export var puzzle_flags: Dictionary = {}
@export var rooms_state: Dictionary = {}
@export var inventory: Array[String] = []

func to_dict() -> Dictionary:
	return {
		"current_scene_path": current_scene_path,
		"puzzle_flags": puzzle_flags.duplicate(true),
		"inventory": inventory.duplicate(),
		"rooms_state": rooms_state.duplicate(true)
	}

func from_dict(data: Dictionary) -> void:
	current_scene_path = data.get("current_scene_path", "res://main.tscn")
	puzzle_flags = data.get("puzzle_flags", {}).duplicate(true)
	inventory.assign(data.get("inventory", []))
	rooms_state = data.get("rooms_state", {}).duplicate(true)
