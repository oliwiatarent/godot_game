extends MarginContainer

@onready var container = $ScrollContainer/VerticalContainer

var is_remapping: bool = false
var action_name: String = ''
var clicked_button: Button = null
var action_display_names: Dictionary = {
	"move_up": "Move Up",
	"move_right": "Move Right",
	"move_down": "Move Down",
	"move_left": "Move Left",
	"left_mouse_click": "Left Mouse Click",
	"equipment_action": "Open Equipment",
	"use_item": "Use Item",
	"toggle_drawing_board": "Toggle Drawing Board",
	"push_to_talk": "Push to Talk Button",
	"next_item": "Next Item",
	"prev_item": "Previous Item",
	"slot_1": "Slot 1",
	"slot_2": "Slot 2",
	"slot_3": "Slot 3",
	"slot_4": "Slot 4",
	"slot_5": "Slot 5",
}
var excluded = ['pause']


func _ready() -> void:
	create_key_nodes()


func _update_ui_state() -> void:
	create_key_nodes()


func create_key_nodes():
	for child in container.get_children():
		child.queue_free()
  
	var events = InputMap.get_actions()
	
	for event in events:
		if event.begins_with("ui_") or event in excluded:
			continue
	
	for action in action_display_names:
		var horizontal_container = HBoxContainer.new()
		var label = Label.new()
		var button = Button.new()
		
		label.text = action_display_names[action]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.theme_type_variation = &"ButtonKeycap"
		button.toggle_mode = true
		
		var action_events = InputMap.action_get_events(action)
		if action_events.size() > 0:
			button.text = action_events[0].as_text().trim_suffix("- Physical")
		else:
			button.text = "None"
			
		button.pressed.connect(_on_button_pressed.bind(button, action))
		
		horizontal_container.add_child(label)
		horizontal_container.add_child(button)
		
		container.add_child(horizontal_container)


func update_button_text() -> void:
	var val = SettingsManager.settings_data.keybindings.get(action_name, 0)
	if val > 0:
		clicked_button.text = OS.get_keycode_string(val)
	elif val < 0:
		clicked_button.text = "Mouse Button " + str(-val)
	else:
		clicked_button.text = "None"


func _on_button_pressed(button, event) -> void:
	if is_remapping and clicked_button != null:
		clicked_button.set_pressed_no_signal(false)
		update_button_text()
			
	is_remapping = true
	button.text = "Press a new button..."
	action_name = event
	clicked_button = button


func _input(event: InputEvent) -> void:
	if not is_remapping:
		return
		
	if event is InputEventKey or event is InputEventMouseButton:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			is_remapping = false
			clicked_button.set_pressed_no_signal(false)
			update_button_text()
			get_viewport().set_input_as_handled()
			return
		
		if event is InputEventMouseButton and not event.pressed:
			return
		
		if event is InputEventKey:
			SettingsManager.settings_data.keybindings[action_name] = event.keycode
		elif event is InputEventMouseButton:
			SettingsManager.settings_data.keybindings[action_name] = -event.button_index
		SettingsManager.is_modified = true
		
		is_remapping = false
		clicked_button.set_pressed_no_signal(false)
		update_button_text()
		
		get_viewport().set_input_as_handled()
