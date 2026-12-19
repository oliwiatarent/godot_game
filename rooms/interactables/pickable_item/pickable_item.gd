extends Area2D
class_name PickableItem

@export_group('Pickable Item Properties')
@export var item_id: String = ""
@export_multiline var label: String = ""
@export var pickup_distance: float = 100.0
@export var multiuse: bool = false
@export var picked_up_state: String = ""
@export var room: String = ""
@export var bypass_distance: bool = false

var is_picked: bool = false

func _ready():
	if picked_up_state != "" and room != "":
		if GameState.get_room_state(room, picked_up_state, false):
			queue_free()


func try_pick_up():
	if is_picked:
		return false
		
	if not bypass_distance:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			var distance = global_position.distance_to(player.global_position)
			if distance > pickup_distance:
				return false

	var data = {
		"id": item_id, 
		"icon": $ItemIcon.texture, 
		"label": label, 
		"multiuse": multiuse
	}
	var equipment = get_tree().get_first_node_in_group("equipment")
	
	if equipment and equipment.has_method("add_item"):
		var success = equipment.add_item(data)
		if success:
			is_picked = true
			if picked_up_state != "" and room != "":
				GameState.set_room_state(room, picked_up_state, true)
			queue_free()
			return true
			
	return false


func _input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if try_pick_up():
			get_viewport().set_input_as_handled()
