extends BaseRoom

@onready var logbook = $Logbook
@onready var logbook_closeup = $LogbookCloseup
@onready var decryptor = $Decryptor
@onready var decryptor_riddle = $DecryptorRiddle
@onready var door = $Door

const ROOM_LEFT = 'ellie_room_1'


func _ready():
	logbook.interacted.connect(_on_logbook_interacted)
	door.interacted.connect(_on_door_interacted)
	decryptor.interacted.connect(_on_decryptor_interacted)
	decryptor_riddle.riddle_closed.connect(_on_decryptor_close_button_pressed)


func _on_door_interacted() -> void:
	main_controller.change_room(ROOM_LEFT, 'Right')


func _on_logbook_interacted() -> void:
	if window_opened:
		return
		
	handle_window_operation()
	change_active_all(false)
	logbook_closeup.show()


func _on_decryptor_interacted():
	if window_opened:
		return
		
	handle_window_operation()
	change_active_all(false)
	decryptor_riddle.show()


func _on_logbook_close_button_pressed() -> void:
	logbook_closeup.hide()
	change_active_all(true)
	handle_window_operation()
	
	
func _on_decryptor_close_button_pressed() -> void:
	decryptor_riddle.hide()
	change_active_all(true)
	handle_window_operation()


func change_active_all(active):
	set_item_active(logbook, active)
	set_item_active(decryptor, active)
	set_item_active(door, active)
