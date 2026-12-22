extends Area2D
class_name InspectableItem

@export_multiline var info_text: String = ""
@export var display_time: float = 4.0
@export var offset: Vector2 = Vector2(0, -40)
@export var one_shot: bool = false

func inspect(pos: Vector2) -> bool:
	if info_text.is_empty():
		return false
	
	var bubble = get_tree().get_first_node_in_group("info_bubble")
	if not bubble:
		return false
	
	bubble.show_info_bubble(info_text, pos + offset, display_time)
	
	if one_shot:
		queue_free()
	
	return true
