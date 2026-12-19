extends Control

@export var animation_duration: float = 0.3
@export var board_peek_height: float = 70.0
@export var board_open_y_ratio: float = 0.37
@export var is_open: bool = false

@export var host_board_texture: Texture2D
@export var client_board_texture: Texture2D

@onready var board_body: Control = %BoardBody
@onready var panel_container: Control = %PanelContainer
@onready var close_board_button: TextureButton = %CloseBoardButton
@onready var undo_button: TextureButton = %CanvasUndoButton
@onready var clear_button: TextureButton = %CanvasClearButton

var tween: Tween
var visible_y: float
var hidden_y: float

func _ready() -> void:
	var is_drawing = MultiplayerManager.is_player_drawing()
	if is_drawing:
		panel_container.texture = host_board_texture
	else:
		panel_container.texture = client_board_texture
		undo_button.visible = false
		clear_button.visible = false
	
	_setup_button_feedback(close_board_button)
	_setup_button_feedback(undo_button)
	_setup_button_feedback(clear_button)
	
	visible_y = get_viewport_rect().size.y * board_open_y_ratio
	hidden_y = get_viewport_rect().size.y - board_peek_height
	board_body.position.y = visible_y if is_open else hidden_y
	close_board_button.visible = is_open
	
	set_board_active(false)
	set_board_open(false)
	
	panel_container.gui_input.connect(_on_panel_container_gui_input)
	EventBus.enable_communication.connect(_on_communication_established)

func set_board_active(is_active: bool) -> void:
	panel_container.visible = is_active

func set_board_open(open_state: bool) -> void:
	if is_open == open_state:
		return
	is_open = open_state
	close_board_button.visible = is_open
	
	if tween and tween.is_valid():
		tween.kill()
	
	var target_y = visible_y if is_open else hidden_y
	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(board_body, "position:y", target_y, animation_duration)

func _on_panel_container_gui_input(event: InputEvent) -> void:
	if not is_open and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			set_board_open(true)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_drawing_board"):
		set_board_open(not is_open)
		get_viewport().set_input_as_handled()

func _on_communication_established():
	set_board_active(true)

func _on_canvas_undo_button_pressed() -> void:
	%CanvasSync.request_undo()

func _on_canvas_clear_button_pressed() -> void:
	%CanvasSync.request_clear()

func _on_close_board_button_pressed() -> void:
	set_board_open(false)

func _setup_button_feedback(btn: TextureButton) -> void:
	if not btn:
		return
	btn.self_modulate = Color(1.0, 1.0, 1.0)
	
	btn.mouse_entered.connect(func():
		if not btn.button_pressed:
			btn.self_modulate = Color(1.25, 1.25, 1.25)
	)
	btn.mouse_exited.connect(func():
		btn.self_modulate = Color(1.0, 1.0, 1.0)
	)
	btn.button_down.connect(func():
		btn.self_modulate = Color(0.8, 0.8, 0.8)
	)
	btn.button_up.connect(func():
		btn.self_modulate = Color(1.25, 1.25, 1.25) if btn.is_hovered() else Color(1.0, 1.0, 1.0)
	)
