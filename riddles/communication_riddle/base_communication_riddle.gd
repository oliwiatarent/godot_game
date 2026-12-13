extends CanvasLayer
class_name BaseCommunicationRiddle

@onready var prompts = $ScrollContainer/Prompts
@onready var scroll_container = $ScrollContainer
@onready var close_button = $CloseButton
@onready var radar_stripe: TextureRect = $RadarStripe
@onready var radar_dot: TextureRect = $RadarDot

var time_elapsed = 0.0

const SAM = 1

signal riddle_closed


func _ready():
	visibility_changed.connect(_on_visibility_changed)
	close_button.pressed.connect(_on_close_button_pressed)
	
	update_prompts()


func waiting_log(delta, message):
	if GameState.get_room_state(self.get('ROOM_ID'), 'waiting_for_response', false):
		time_elapsed += delta

		if time_elapsed >= 2.0:
			time_elapsed = 0.0
			append_log(message)
	else:
		time_elapsed = 0.0


func calculate_radar_properties(pivot_offset_x):
	radar_stripe.pivot_offset = Vector2(pivot_offset_x, radar_stripe.size.y)
	
	var stripe_center = radar_stripe.global_position + radar_stripe.pivot_offset
	var dot_center = radar_dot.global_position + (radar_dot.size / 2.0)
	
	radar_dot.modulate.a = 0.0
	
	return rad_to_deg((dot_center - stripe_center).angle())


func change_radar_objects(dot_angle, delta, fade_speed, diff_1, diff_2):
	radar_stripe.rotation_degrees += 90.0 * delta
	
	var current = wrapf(radar_stripe.rotation_degrees - 45.0, 0.0, 360.0)
	var target = wrapf(dot_angle, 0.0, 360.0)
	
	var diff = wrapf(current - target, -180.0, 180.0)
	
	if diff >= diff_1 and diff <= diff_2:
		radar_dot.modulate.a = 1.0
	else:
		radar_dot.modulate.a = move_toward(radar_dot.modulate.a, 0.0, delta * fade_speed)
		
		
func append_log(new_message: String) -> void:
	prompts.text += '> ' + new_message + '\n'
	GameState.set_room_state(self.get('ROOM_ID'), 'communication_riddle_prompts', prompts.text)
		
	await get_tree().process_frame
	await get_tree().process_frame
	scroll_container.scroll_vertical = scroll_container.get_v_scroll_bar().max_value
	
	
func update_prompts():
	prompts.text = GameState.get_room_state(self.get('ROOM_ID'), 'communication_riddle_prompts', '')
	
	scroll_prompts_to_bottom()
		
		
func _on_close_button_pressed() -> void:
	riddle_closed.emit()
	
	
func _on_visibility_changed():
	scroll_prompts_to_bottom()
	

func scroll_prompts_to_bottom():
	await get_tree().process_frame
	await get_tree().process_frame
	scroll_container.scroll_vertical = scroll_container.get_v_scroll_bar().max_value
