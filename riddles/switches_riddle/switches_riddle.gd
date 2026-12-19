@tool
extends CanvasLayer

@export_group('Riddle Parameters')
@export var room_id: String = ''
@export var rows: int = 4
@export var columns: int = 4
@export var active_grid: Array[bool] = []
@export var final_grid: Array[bool] = []
@export var button_size: Vector2 = Vector2(115, 115)
@export var lit_texture: Texture2D
@export var state_prefix: String

@onready var grid = $GridContainer

var buttons_list = []
var riddle_solved = false

var green = Color.from_rgba8(44, 199, 92, 255)
var red = Color.from_rgba8(189, 9, 10, 255)

signal riddle_completed

func _ready():
	apply_riddle_state()
	grid.columns = columns
	
	if active_grid.size() != rows * columns:
		active_grid.resize(rows * columns)
	if final_grid.size() != rows * columns:
		final_grid.resize(rows * columns)
	
	generate_grid()
	
	
func generate_grid():
	for row in range(rows):
		for col in range(columns):
			var button = TextureButton.new()
			button.custom_minimum_size = button_size
			button.ignore_texture_size = true
			button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			button.pressed.connect(_on_button_clicked.bind(row, col))

			grid.add_child(button)
			buttons_list.append(button)
			refresh_all_buttons()
	
	
func refresh_all_buttons() -> void:
	for i in range(buttons_list.size()):
		update_single_button_visual(i)


func update_single_button_visual(index: int) -> void:
	if index < 0 or index >= buttons_list.size():
		return

	var button = buttons_list[index]
	var is_lit = active_grid[index]
	button.texture_normal = lit_texture if is_lit else null


func change_button_state(row, col):
	if row < 0 or row >= rows or col < 0 or col >= columns:
		return
		
	var index = row * columns + col
	active_grid[index] = not active_grid[index]
	
	update_single_button_visual(index)
			
			
func check_grid():
	if active_grid == final_grid:
		riddle_completed.emit()
	return active_grid == final_grid


func _on_button_clicked(row, col):
	if not GameState.get_flag(state_prefix + '_switches_riddle', false, 'shared'):
		change_button_state(row, col)
		change_button_state(row + 1, col)
		change_button_state(row - 1, col)
		change_button_state(row, col + 1)
		change_button_state(row, col - 1)
		
		riddle_solved = check_grid()
	
	
	
func apply_riddle_state():
	if GameState.get_flag(state_prefix + '_switches_riddle', false, 'shared'):
		active_grid = final_grid
