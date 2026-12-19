extends BaseCommunicationRiddle

var dot_angle: float = 0.0
var fade_speed: float = 1.5
var sam_waiting_for_response = false

const ROOM_ID = 'ellie_room_1'

func _ready() -> void:
	super._ready()
	
	dot_angle = calculate_radar_properties()
	EventBus.communication_riddle.connect(_on_message_received)
	
	if GameState.get_flag("comm_riddle_solved", false, "shared"):
		EventBus.enable_objects.emit()
		EventBus.enable_communication.emit()
		return


func _process(delta: float) -> void:
	change_radar_objects(dot_angle, delta, fade_speed, 5.0, 50.0)
	
	waiting_log(delta, 'Establishing connection...')
	
	
func _unhandled_input(event: InputEvent) -> void:
	if not GameState.get_flag('comm_sam_waiting_for_response', false):
		return
		
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Y:
			append_log('Y')
			GameState.set_flag('comm_sam_waiting_for_response', false)
			GameState.set_flag('comm_waiting_for_response', true)
			MultiplayerManager.send_message('CommunicationRiddle;ellie_responded')
	
	
func _on_message_received(message: String):
	if message == 'sam_button_pressed':
		append_log('Attempt to establish communication [Y]')
		GameState.set_flag('comm_sam_waiting_for_response', true)
		
	if message == 'sam_second_button_pressed':
		append_log('Voice transmission established')
		GameState.set_flag('comm_waiting_for_response', false)
		EventBus.enable_objects.emit()
		EventBus.enable_communication.emit()
		MultiplayerManager.send_message('CommunicationRiddle;ellie_connection_established')
