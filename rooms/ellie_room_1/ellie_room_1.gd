extends BaseRoom

@onready var board = $Board
@onready var board_extended = $BoardExtended
@onready var board_sprite = $BoardExtended/Texture
@onready var background = $Background
@onready var desk = $Riddle
@onready var riddle = $EllieCommunicationRiddle
@onready var picture = $BoardExtended/Picture
@onready var door_right = $DoorRight

var room_right = 'ellie_room_2'

const board_texture_without_pic = preload("res://assets/rooms/Ellie_room_1/pokoj_1_ellie_tablica_no_pic.png")
const background_texture_without_pic = preload("res://assets/rooms/Ellie_room_1/pokoj_ellie_bez_zdj.png")
const picture_texture = preload("res://assets/items/item_Ellie_zdjecie.png")

var picture_taken = false
var window_opened = false
var riddle_completed = false


func _ready() -> void:
	set_item_active(board, false)
	set_item_active(picture, false)
	set_item_active(door_right, false)
	riddle.riddle_closed.connect(_on_close_riddle_button_pressed)
	EventBus.enable_objects.connect(_on_voice_connection_established)


func _on_board_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if window_opened:
			return
		
		change_active_all(false)
		
		if not picture_taken:
			set_item_active(picture, true)

		window_opened = handle_window_operation(window_opened)
		board_extended.show()


func _on_board_close_button_pressed() -> void:
	change_active_all(true)
	set_item_active(picture, false)
	board_extended.hide()
	window_opened = handle_window_operation(window_opened)


func _on_picture_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not picture_taken:
			var data = {"id": 'picture', "icon": picture_texture, "label": 'Picture', "multiuse": true}
			var equipment = get_tree().get_first_node_in_group("equipment")
			
			if equipment and equipment.has_method("add_item"):
				var success = equipment.add_item(data)
				if success:
					board_sprite.texture = board_texture_without_pic
					background.texture = background_texture_without_pic
					picture_taken = true
					set_item_active(picture, false)
					


func _on_riddle_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if window_opened:
			return
			
		change_active_all(false)
		
		window_opened = handle_window_operation(window_opened)
		riddle.show()
		
		
func _on_close_riddle_button_pressed():
	if riddle_completed:
		change_active_all(true)
	else:
		set_item_active(desk, true)
		
	window_opened = handle_window_operation(window_opened)
	riddle.hide()
	
	
func _on_voice_connection_established():
	riddle_completed = true
	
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
			
		main_controller.change_room(room_right)
