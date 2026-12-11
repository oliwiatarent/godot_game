extends Node

signal game_loaded
signal state_updated

const SAVE_LOCATION = "user://saved.tres"

var save_data: GameStateData = GameStateData.new()

func _ready() -> void:
	_update_current_scene_path()

func _update_current_scene_path() -> void:
	if not is_inside_tree():
		return
	var current_scene = get_tree().current_scene
	if current_scene != null and not current_scene.scene_file_path.is_empty():
		if save_data.current_scene_path != current_scene.scene_file_path:
			save_data.current_scene_path = current_scene.scene_file_path
			state_updated.emit()

func save_game() -> Error:
	_update_current_scene_path()
	var err = ResourceSaver.save(save_data, SAVE_LOCATION)
	if err != OK:
		push_error("Error: Could not save game (%s)" % error_string(err))
	return err

func load_game() -> Error:
	if not FileAccess.file_exists(SAVE_LOCATION):
		push_warning("Warning: No save file found")
		return ERR_FILE_NOT_FOUND
	
	var loaded = ResourceLoader.load(SAVE_LOCATION, "", ResourceLoader.CACHE_MODE_IGNORE)
	if loaded == null or not (loaded is GameStateData):
		push_error("Error: Damaged save file")
		return ERR_FILE_CORRUPT
	
	save_data = loaded.duplicate(true)
	game_loaded.emit()
	state_updated.emit()
	return OK

func apply_remote_state(state_data_dict: Dictionary) -> void:
	save_data.from_dict(state_data_dict)
	game_loaded.emit()
	state_updated.emit()

func set_puzzle_flag(flag_name: String, value: Variant) -> void:
	save_data.puzzle_flags[flag_name] = value
	state_updated.emit()

func get_puzzle_flag(flag_name: String) -> Variant:
	return save_data.puzzle_flags.get(flag_name)
	
func set_room_state(room_id: String, key: String, value: Variant) -> void:
	if not save_data.rooms_state.has(room_id):
		save_data.rooms_state[room_id] = {}
	save_data.rooms_state[room_id][key] = value
	state_updated.emit()
	
func get_room_state(room_id: String, key: String, default: Variant = null) -> Variant:
	if not save_data.rooms_state.has(room_id):
		return default
	return save_data.rooms_state[room_id].get(key, default)

func add_item(item_id: String) -> void:
	if not save_data.inventory.has(item_id):
		save_data.inventory.append(item_id)
		state_updated.emit()

func remove_item(item_id: String) -> void:
	if save_data.inventory.has(item_id):
		save_data.inventory.erase(item_id)
		state_updated.emit()
