extends Node

@warning_ignore("unused_signal") signal game_loaded
signal state_updated

const SAVE_LOCATION = "user://saved.tres"

var autosave_enabled: bool = true
var save_data: GameStateData = GameStateData.new()

func _ready() -> void:
	state_updated.connect(trigger_autosave)

func trigger_autosave() -> void:
	if not autosave_enabled:
		return
	MultiplayerManager.request_host_save()

func get_local_role() -> String:
	return "host" if MultiplayerManager.is_host() else "client"

func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_LOCATION)

func reset_state() -> void:
	save_data = GameStateData.new()
	state_updated.emit()

func _resolve_flag_scope(scope: String) -> String:
	if scope == "local":
		return get_local_role()
	return scope

# Save file

func save_game() -> Error:
	if not MultiplayerManager.is_host():
		return OK
	var err = ResourceSaver.save(save_data, SAVE_LOCATION)
	if err != OK:
		push_error("Error: Could not save game (%s)" % error_string(err))
	return err

func load_game() -> Error:
	if not MultiplayerManager.is_host():
		return OK
	if not has_save_file():
		push_warning("Warning: No save file found")
		return ERR_FILE_NOT_FOUND
	
	var loaded = ResourceLoader.load(SAVE_LOCATION, "", ResourceLoader.CACHE_MODE_IGNORE)
	if loaded == null or not (loaded is GameStateData):
		push_error("Error: Damaged save file")
		return ERR_FILE_CORRUPT
	
	save_data = loaded.duplicate(true)
	game_loaded.emit()
	return OK

# Save data

func set_player_position(pos: Vector2) -> void:
	var role = get_local_role()
	save_data.player_positions[role] = pos
	MultiplayerManager.sync_client_position(pos)
	state_updated.emit()

func get_player_position() -> Variant:
	var role = get_local_role()
	return save_data.player_positions.get(role, null)

func set_player_scene(scene_path: String) -> void:
	var role = get_local_role()
	save_data.player_scenes[role] = scene_path
	MultiplayerManager.sync_client_scene(scene_path)
	state_updated.emit()

func get_player_scene() -> String:
	var role = get_local_role()
	return save_data.player_scenes.get(role, GameStateData.DEFAULT_SCENE)

func set_local_inventory(item_ids: Array) -> void:
	var role = get_local_role()
	save_data.player_inventories[role] = item_ids.duplicate(true)
	MultiplayerManager.sync_client_inventory(item_ids)
	state_updated.emit()

func get_local_inventory() -> Array:
	var role = get_local_role()
	var result = []
	for id in save_data.player_inventories.get(role, []):
		result.append(id)
	return result

func set_flag(flag_name: String, value: Variant, scope: String = "local") -> void:
	var target_scope = _resolve_flag_scope(scope)
	if target_scope == "shared" and not MultiplayerManager.is_host():
		MultiplayerManager.sync_flag(target_scope, flag_name, value)
		return
	if not save_data.puzzle_flags.has(target_scope):
		save_data.puzzle_flags[target_scope] = {}
	save_data.puzzle_flags[target_scope][flag_name] = value
	MultiplayerManager.sync_flag(target_scope, flag_name, value)
	state_updated.emit()

func get_flag(flag_name: String, default_value: Variant = false, scope: String = "local") -> Variant:
	var target_scope = _resolve_flag_scope(scope)
	return save_data.puzzle_flags.get(target_scope, {}).get(flag_name, default_value)

func set_room_state(room_id: String, key: String, value: Variant, scope: String = "local") -> void:
	var target_scope = _resolve_flag_scope(scope)
	if target_scope == "shared" and not MultiplayerManager.is_host():
		MultiplayerManager.sync_room_state(target_scope, room_id, key, value)
		return
	if not save_data.rooms_state.has(target_scope):
		save_data.rooms_state[target_scope] = {}
	if not save_data.rooms_state[target_scope].has(room_id):
		save_data.rooms_state[target_scope][room_id] = {}
	save_data.rooms_state[target_scope][room_id][key] = value
	MultiplayerManager.sync_room_state(target_scope, room_id, key, value)
	state_updated.emit()

func get_room_state(room_id: String, key: String, default: Variant = null, scope: String = "local") -> Variant:
	var target_scope = _resolve_flag_scope(scope)
	return save_data.rooms_state.get(target_scope, {}).get(room_id, {}).get(key, default)

# Syncing

func apply_remote_state(state_data_dict: Dictionary) -> void:
	save_data.from_dict(state_data_dict)
