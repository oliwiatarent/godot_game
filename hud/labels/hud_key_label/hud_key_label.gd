extends Label

@export var action_name: StringName

func _ready() -> void:
	SettingsManager.keybindings_updated.connect(_update_text)
	_update_text()

func _update_text() -> void:
	text = SettingsManager.get_action_key_text(action_name)
