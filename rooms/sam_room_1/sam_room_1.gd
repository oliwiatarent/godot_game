extends BaseRoom

@onready var locker = $Locker
@onready var door = $Door
@onready var extended_locker = $LockerExtended
@onready var opened_locker = $LockerOpened
@onready var card = $LockerOpened/Card
@onready var panel = $Panel
@onready var riddle = $SamCommunicationRiddle
@onready var extended_door = $DoorExtended
@onready var card_drop_area = $DoorExtended/CardDropArea
@onready var panel_glow = $PanelGlow
@onready var reader_unlocked = $DoorExtended/ReaderUnlockedTexture
@onready var door_collision = $DoorExtended/DoorCollision

var window_opened = false

var ROOM_ID = 'sam_room_1'
var ROOM_RIGHT = 'sam_room_2'

func _ready() -> void:
	riddle.riddle_closed.connect(_on_close_riddle_button_pressed)
	EventBus.enable_objects.connect(_on_voice_connection_established)
	EventBus.sam_door_open.connect(_on_access_card_used)
	EventBus.panel_turned_on.connect(_on_panel_turned_on)
	
	apply_room_state()


func _on_locker_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if window_opened:
			return
		
		set_item_active(panel, false)
		extended_locker.show()
		window_opened = handle_window_operation(window_opened)


func _on_locker_extended_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		extended_locker.hide()
		opened_locker.show()
		
		if not GameState.get_room_state(ROOM_ID, 'access_card_picked_up', false):
			set_item_active(card, true)
		else:
			set_item_active(card, false)


func _on_locker_opened_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if is_mouse_over_pickable_item():
			return
			
		opened_locker.hide()
		extended_locker.show()
		set_item_active(card, false)


func _on_locker_close_button_pressed() -> void:
	opened_locker.hide()
	extended_locker.hide()
	set_item_active(card, false)
	set_item_active(panel, true)
	window_opened = handle_window_operation(window_opened)


func _on_door_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if window_opened:
			return
			
		change_active_all(false)
		extended_door.show()
		if GameState.get_room_state(ROOM_ID, 'door_unlocked', false):
			change_door_status()
		window_opened = handle_window_operation(window_opened)
		

func _on_door_extended_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		EventBus.enable_walking.emit()
		window_opened = false
		main_controller.change_room(ROOM_RIGHT)


func _on_door_close_button_pressed() -> void:
	extended_door.hide()
	change_active_all(true)
	window_opened = handle_window_operation(window_opened)


func _on_panel_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if window_opened:
			return
			
		change_active_all(false)
			
		riddle.show()
		window_opened = handle_window_operation(window_opened)
		
		
func _on_close_riddle_button_pressed():
	if GameState.get_room_state(ROOM_ID, 'riddle_completed', false):
		change_active_all(true)
	else:
		set_item_active(panel, true)
		
	riddle.hide()
	window_opened = handle_window_operation(window_opened)
	

func _on_voice_connection_established():
	GameState.set_room_state(ROOM_ID, 'riddle_completed', true)
	
	if not window_opened:
		change_active_all(true)
	
	
func change_active_all(active: bool):
	set_item_active(locker, active)
	set_item_active(panel, active)
	set_item_active(door, active)
	
	
func _on_access_card_used():
	change_door_status()
	GameState.set_room_state(ROOM_ID, 'door_unlocked', true)
	

func _on_panel_turned_on():
	panel_glow.show()
	GameState.set_room_state(ROOM_ID, 'panel_turned_on', true)
	
	
func apply_room_state():
	var panel_on = GameState.get_room_state(ROOM_ID, 'panel_turned_on', false)
	panel_glow.visible = panel_on

	var riddle_completed = GameState.get_room_state(ROOM_ID, 'riddle_completed', false)
	if not riddle_completed:
		set_item_active(locker, false)
		set_item_active(door, false)
		set_item_active(card, false)

	
func change_door_status():
	door_collision.disabled = false
	reader_unlocked.visible = true
	set_item_active(card_drop_area, false)
	
