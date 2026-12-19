extends BaseRoom

var room_left = 'sam_room_1'

func _on_door_left_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		main_controller.change_room(room_left, 'Right')
