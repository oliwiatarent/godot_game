@tool
extends TextureButton
class_name InteractiveButton

const COLOR_NORMAL = Color(1.0, 1.0, 1.0, 1.0)
const COLOR_HOVER = Color(1.25, 1.25, 1.25, 1.0)
const COLOR_PRESSED = Color(0.8, 0.8, 0.8, 1.0)

var is_button_hovered = false
var is_button_pressed = false

func _ready() -> void:
	self_modulate = COLOR_NORMAL

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)


func _on_mouse_entered() -> void:
	is_button_hovered = true
	update_visual_state()


func _on_mouse_exited() -> void:
	is_button_hovered = false
	update_visual_state()


func _on_button_down() -> void:
	is_button_pressed = true
	update_visual_state()


func _on_button_up() -> void:
	is_button_pressed = false
	update_visual_state()


func update_visual_state() -> void:
	if is_button_pressed:
		self_modulate = COLOR_PRESSED
	elif is_button_hovered:
		self_modulate = COLOR_HOVER
	else:
		self_modulate = COLOR_NORMAL


func set_pressed_visual(pressed: bool) -> void:
	is_button_pressed = pressed
	update_visual_state()
