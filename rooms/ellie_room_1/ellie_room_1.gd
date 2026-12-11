extends BaseRoom

@onready var board = $Board
@onready var board_extended = $BoardExtended
@onready var board_without_picture = $BoardExtended/BoardWithoutPicture
@onready var background_without_picture = $BackgroundWithoutPicture
@onready var desk = $Riddle
@onready var riddle = $EllieCommunicationRiddle
@onready var picture = $BoardExtended/Picture
@onready var door_right = $DoorRight

const picture_texture = preload("res://assets/items/item_Ellie_zdjecie.png")

const ROOM_ID = 'ellie_room_1'
const ROOM_RIGHT = 'ellie_room_2'

func _ready() -> void:
	riddle.riddle_closed.connect(_on_close_riddle_button_pressed)
	EventBus.enable_objects.connect(_on_voice_connection_established)
	
	apply_room_state()


func _on_board_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if window_opened:
			return
		
		change_active_all(false)
		
		if not GameState.get_room_state(ROOM_ID, 'picture_taken', false):
			set_item_active(picture, true)

		handle_window_operation()
		board_extended.show()


func _on_board_close_button_pressed() -> void:
	change_active_all(true)
	set_item_active(picture, false)
	board_extended.hide()
	handle_window_operation()


func _on_picture_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not GameState.get_room_state(ROOM_ID, 'picture_taken', false):
			var data = {"id": 'picture', "icon": picture_texture, "label": 'Picture', "multiuse": true}
			var equipment = get_tree().get_first_node_in_group("equipment")
			
			if equipment and equipment.has_method("add_item"):
				var success = equipment.add_item(data)
				if success:
					change_picture_visibility_status()
					GameState.set_room_state(ROOM_ID, 'picture_taken', true)
					set_item_active(picture, false)
					


func _on_riddle_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if window_opened:
			return
			
		change_active_all(false)
		
		handle_window_operation()
		riddle.show()
		
		
func _on_close_riddle_button_pressed():
	if GameState.get_room_state(ROOM_ID, 'riddle_completed', false):
		change_active_all(true)
	else:
		set_item_active(desk, true)
		
	handle_window_operation()
	riddle.hide()
	
	
func _on_voice_connection_established():
	GameState.set_room_state(ROOM_ID, 'riddle_completed', true)
	
	if not window_opened:
		change_active_all(true)


func change_active_all(active: bool):
	set_item_active(board, active)
	set_item_active(desk, active)
	set_item_active(door_right, active)


func _on_door_right_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if window_opened:
			return
			
		main_controller.change_room(ROOM_RIGHT)
		
		
func apply_room_state():
	var riddle_completed = GameState.get_room_state(ROOM_ID, 'riddle_completed', false)
	if not riddle_completed:
		set_item_active(board, false)
		set_item_active(picture, false)
		set_item_active(door_right, false)
		
	var picture_taken = GameState.get_room_state(ROOM_ID, 'picture_taken', false)
	if riddle_completed and picture_taken:
		change_picture_visibility_status()
		
		
func change_picture_visibility_status():
	set_item_active(picture, false)
	board_without_picture.visible = true
	background_without_picture.visible = true
