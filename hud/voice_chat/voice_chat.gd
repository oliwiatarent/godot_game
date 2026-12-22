extends CanvasLayer

@onready var push_to_talk_button: InteractiveButton = $PushToTalkButton


func _ready() -> void:
	push_to_talk_button.visible = false
	EventBus.enable_communication.connect(_on_communication_established)


func _input(event: InputEvent) -> void:
	if not push_to_talk_button.visible or not MultiplayerManager.vc:
		return
	
	if event.is_action_pressed("push_to_talk") and not event.is_echo():
		MultiplayerManager.vc.set_mic_active(true)
		push_to_talk_button.set_pressed_visual(true)
	elif event.is_action_released("push_to_talk"):
		MultiplayerManager.vc.set_mic_active(false)
		push_to_talk_button.set_pressed_visual(false)


func _on_communication_established():
	if MultiplayerManager.vc and push_to_talk_button:
		push_to_talk_button.visible = MultiplayerManager.vc.can_transmit


func _on_push_to_talk_button_button_down() -> void:
	MultiplayerManager.vc.set_mic_active(true)


func _on_push_to_talk_button_button_up() -> void:
	MultiplayerManager.vc.set_mic_active(false)
