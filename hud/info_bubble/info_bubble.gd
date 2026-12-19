extends CanvasLayer

@onready var bubble: PanelContainer = $PanelContainer
@onready var label: Label = $PanelContainer/InfoLabel
@onready var timer: Timer = $FadeoutTimer

@export var fade_duration: float = 0.5

var _fade_tween: Tween
var is_showing: bool = false

func _ready() -> void:
	bubble.hide()
	timer.timeout.connect(hide_info_bubble)

func show_info_bubble(text: String, pos: Vector2, duration: float = 4.0) -> void:
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	
	label.text = text
	bubble.modulate.a = 1.0
	bubble.show()
	
	bubble.reset_size()
	var bubble_size = bubble.get_combined_minimum_size()
	
	var viewport_size = get_viewport().get_visible_rect().size
	var target_pos = Vector2(
		clamp(pos.x, 16.0, viewport_size.x - bubble_size.x - 16.0),
		clamp(pos.y, 16.0, viewport_size.y - bubble_size.y - 16.0)
	)
	bubble.position = target_pos
	is_showing = true
	timer.start(duration)

func hide_info_bubble() -> void:
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(bubble, "modulate:a", 0.0, fade_duration)
	_fade_tween.tween_callback(bubble.hide)
	timer.stop()
	is_showing = false

func _input(event: InputEvent) -> void:
	if not is_showing:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		hide_info_bubble()
