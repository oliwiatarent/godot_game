extends Node

signal keybindings_updated

const SETTINGS_FILE = "user://settings.tres"

var settings_data: SettingsData = SettingsData.new()
var is_modified: bool = false

func _ready() -> void:
	load_settings()

func save_settings() -> void:
	ResourceSaver.save(settings_data, SETTINGS_FILE)
	apply_settings()
	is_modified = false

func load_settings():
	if not FileAccess.file_exists(SETTINGS_FILE):
		return
	settings_data = ResourceLoader.load(SETTINGS_FILE).duplicate(true)
	
	apply_settings()
	is_modified = false

func apply_settings() -> void:
	GameState.autosave_enabled = settings_data.autosave_enabled
	
	var current_window_size = DisplayServer.window_get_size()
	var current_fullscreen = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	
	if current_window_size != settings_data.resolution or current_fullscreen != settings_data.fullscreen:
		if settings_data.fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_size(settings_data.resolution)
		
		@warning_ignore("integer_division")
		var screen_center = DisplayServer.screen_get_position() + (DisplayServer.screen_get_size() / 2)
		@warning_ignore("integer_division")
		var window_position = screen_center - (settings_data.resolution / 2)
		DisplayServer.window_set_position(window_position)
	
	for action in settings_data.keybindings:
		var val = settings_data.keybindings[action]
		InputMap.action_erase_events(action)
			
		if val > 0:
			var new_event = InputEventKey.new()
			new_event.keycode = val
			InputMap.action_add_event(action, new_event)
		elif val < 0:
			var new_event = InputEventMouseButton.new()
			new_event.button_index = -val
			InputMap.action_add_event(action, new_event)
	
	keybindings_updated.emit()
	
	for bus_name in settings_data.sound_levels:
		pass
		# TODO: aplikowanie poziomów głośności

func get_action_key_text(action: StringName) -> String:
	var events = InputMap.action_get_events(action)
	if events.is_empty():
		return "None"
	
	var event = events[0]
	if event is InputEventKey:
		var code = event.keycode if event.keycode != 0 else event.physical_keycode
		return OS.get_keycode_string(code)
	elif event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT: return "LMB"
			MOUSE_BUTTON_RIGHT: return "RMB"
			MOUSE_BUTTON_MIDDLE: return "MMB"
			_: return "MB" + str(event.button_index)
	
	return event.as_text()
