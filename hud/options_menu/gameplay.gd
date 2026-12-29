extends MarginContainer

@onready var autosave_check_box: CheckBox = $VerticalContainer/AutosaveContainer/AutosaveCheckBox


func _ready() -> void:
	_update_ui_state()


func _update_ui_state() -> void:
	autosave_check_box.set_pressed_no_signal(SettingsManager.settings_data.autosave_enabled)


func _on_autosave_check_box_toggled(toggled_on: bool) -> void:
	SettingsManager.settings_data.autosave_enabled = toggled_on
	SettingsManager.apply_settings()
	SettingsManager.is_modified = true
