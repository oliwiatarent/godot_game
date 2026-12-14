extends Resource
class_name GameStateData

const DEFAULT_SCENE: String = "res://main.tscn"

@export var player_scenes: Dictionary = {
	"host": DEFAULT_SCENE,
	"client": DEFAULT_SCENE
}
@export var player_inventories: Dictionary = {
	"host": [],
	"client": []
}
@export var puzzle_flags: Dictionary = {
	"host": {},
	"client": {},
	"shared": {}
}
@export var rooms_state: Dictionary = {
	"host": {},
	"client": {}
}
@export var player_positions: Dictionary = {}

func to_dict() -> Dictionary:
	return {
		"player_scenes": player_scenes.duplicate(true),
		"player_inventories": player_inventories.duplicate(true),
		"player_positions": player_positions.duplicate(true),
		"puzzle_flags": puzzle_flags.duplicate(true),
		"rooms_state": rooms_state.duplicate(true)
	}

func from_dict(data: Dictionary) -> void:
	player_scenes = data.get("player_scenes").duplicate(true)
	player_inventories = data.get("player_inventories").duplicate(true)
	player_positions = data.get("player_positions").duplicate(true)
	rooms_state = data.get("rooms_state").duplicate(true)
	
	var loaded_flags = data.get("puzzle_flags", {})
	puzzle_flags = {
		"host": loaded_flags.get("host", {}).duplicate(true),
		"client": loaded_flags.get("client", {}).duplicate(true),
		"shared": loaded_flags.get("shared", {}).duplicate(true)
	}
