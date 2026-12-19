extends BaseRoom

@onready var window = $Window
@onready var lock = $Lock
@onready var panel = $Panel
@onready var door_right = $DoorRight
@onready var door_left = $DoorLeft
@onready var door_middle = $DoorMiddle
@onready var window_closeup = $WindowCloseup
@onready var window_lit_tube = $WindowCloseup/WindowTube5Lit
@onready var lit_tube = $WindowTubeLit
@onready var symbol = $WindowCloseup/SymbolSpine
@onready var letter_lock = $LetterLockRiddle
@onready var panel_closeup = $PanelCloseup
@onready var door_closeup = $DoorRightCloseup
@onready var switches_riddle = $PanelCloseup/SwitchesRiddle
@onready var test_door_open = $TestDoorOpen
@onready var lock_open = $LockOpen

const ROOM_ID = 'sam_room_2'
const ROOM_LEFT = 'sam_room_1'


func _ready():
	window.interacted.connect(_on_window_interacted)
	lock.interacted.connect(_on_lock_interacted)
	letter_lock.riddle_closed.connect(_on_lock_close_button_pressed)
	panel.interacted.connect(_on_panel_interacted)
	door_right.interacted.connect(_on_door_right_interacted)
	door_left.interacted.connect(_on_door_left_interacted)
	switches_riddle.riddle_completed.connect(_on_switches_riddle_completed)
	letter_lock.riddle_completed.connect(_on_letter_lock_riddle_completed)
	
	apply_room_state()


func _on_door_left_interacted() -> void:
	main_controller.change_room(ROOM_LEFT, 'Right')


func _on_window_interacted() -> void:
	if window_opened:
		return
		
	handle_window_operation()
	change_active_all(false)
	window_closeup.show()
	
	if GameState.get_room_state(ROOM_ID, 'switches_riddle', false): # TODO: podmienić
		window_lit_tube.show()
		symbol.show()
		


func _on_lock_interacted() -> void:
	if window_opened:
		return
		
	handle_window_operation()
	change_active_all(false)
	letter_lock.show()
	

func _on_panel_interacted() -> void:
	if window_opened:
		return
		
	handle_window_operation()
	change_active_all(false)
	panel_closeup.show()
	switches_riddle.show()
		
		
func _on_door_right_interacted() -> void:
	if window_opened:
		return
		
	handle_window_operation()
	change_active_all(false)
	door_closeup.show()


func _on_window_close_button_pressed() -> void:
	window_closeup.hide()
	change_active_all(true)
	handle_window_operation()
	
	
func _on_lock_close_button_pressed() -> void:
	letter_lock.hide()
	change_active_all(true)
	handle_window_operation()
	
	
func _on_panel_close_button_pressed() -> void:
	panel_closeup.hide()
	switches_riddle.hide()
	change_active_all(true)
	handle_window_operation()
	
	
func _on_door_close_button_pressed() -> void:
	door_closeup.hide()
	change_active_all(true)
	handle_window_operation()
	
	
func _on_switches_riddle_completed():
	GameState.set_room_state(ROOM_ID, 'switches_riddle', true) # TODO: podmienić
	lit_tube.show()
	
	
func _on_letter_lock_riddle_completed():
	GameState.set_room_state(ROOM_ID, 'letter_lock_riddle', true)
	test_door_open.show()
	lock_open.show()
	
	
func change_active_all(active):
	set_item_active(window, active)
	set_item_active(lock, active)
	set_item_active(panel, active)
	set_item_active(door_right, active)
	set_item_active(door_left, active)
	
	if GameState.get_room_state(ROOM_ID, 'letter_lock_riddle', false): # TODO: podmienić
		set_item_active(door_middle, active)


# TODO: podmienić
func apply_room_state():
	set_item_active(door_middle, false)
	
	if GameState.get_room_state(ROOM_ID, 'switches_riddle', false):
		lit_tube.show()
	
	if GameState.get_room_state(ROOM_ID, 'letter_lock_riddle', false):
		test_door_open.show()
		lock_open.show()
		set_item_active(door_middle, true)
		
