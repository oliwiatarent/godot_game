extends BaseLetterLockRiddle

@onready var up_buttons_row: HBoxContainer = $UpButtonsRow
@onready var letters_row: HBoxContainer = $LettersRow
@onready var letters_row_down: HBoxContainer = $DownLettersRow
@onready var letters_row_up: HBoxContainer = $UpLettersRow
@onready var down_buttons_row: HBoxContainer = $DownButtonsRow
@onready var letter_lock_closeup = $LetterLockCloseup

var letters: Array[String] = ['T', 'E', 'R', 'C', 'S', 'P', 'A', 'Z', 'I', 'L']
var target_word: String = 'TERCES'
var initial_word: String = 'AAAAAA'

var indices: Array[int] = []
var labels: Array[Label] = []
var labels_up: Array[Label] = []
var labels_down: Array[Label] = []
var texture_opened = preload("res://assets/rooms/Sam_room_2/obj_sam_letter_lock_open.png")

signal riddle_completed


func _ready() -> void:
	super._ready()
	
	apply_riddle_state()
	
	setup_rows()
	init_indices()
	refresh_all()


func init_indices() -> void:
	indices.resize(column_count)
	for i in range(column_count):
		var letter = initial_word[i] if i < initial_word.length() else letters[0]
		var found = letters.find(letter)
		indices[i] = found if found != -1 else 0


func setup_rows() -> void:
	up_buttons_row.add_theme_constant_override('separation', button_h_separation)
	down_buttons_row.add_theme_constant_override('separation', button_h_separation)
	letters_row.add_theme_constant_override('separation', h_separation)
	letters_row_up.add_theme_constant_override('separation', h_separation)
	letters_row_down.add_theme_constant_override('separation', h_separation)

	for i in range(column_count):
		up_buttons_row.add_child(generate_button(i, 1))

		generate_label(letters_row, labels)
		generate_label(letters_row_up, labels_up, Color(0.433, 0.433, 0.433, 1.0))
		generate_label(letters_row_down, labels_down, Color(0.433, 0.433, 0.433, 1.0))

		down_buttons_row.add_child(generate_button(i, -1))


func refresh_column(col_index: int) -> void:
	if letters.is_empty():
		return

	var count = letters.size()
	var current_index = indices[col_index]
	var prev_index = posmod(current_index - 1, count)
	var next_index = posmod(current_index + 1, count)

	labels_up[col_index].text = letters[prev_index]
	labels[col_index].text = letters[current_index]
	labels_down[col_index].text = letters[next_index]


func refresh_all() -> void:
	for i in range(column_count):
		refresh_column(i)


func get_current_word() -> String:
	var result = ''
	for i in indices:
		result += letters[i]
	return result


func generate_button(i, delta):
	var button = TextureButton.new()
	button.custom_minimum_size = button_size
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(_on_step_pressed.bind(i, delta))
	return button


func _on_step_pressed(col_index: int, delta: int) -> void:
	if GameState.get_flag('sam_letter_lock_riddle', false, 'shared'):
		return

	indices[col_index] = posmod(indices[col_index] + delta, letters.size())
	refresh_column(col_index)
	animate_step(col_index, delta)

	if get_current_word() == target_word:
		riddle_completed.emit()
		letter_lock_closeup.texture = texture_opened


func apply_riddle_state():
	if GameState.get_flag('sam_letter_lock_riddle', false, 'shared'):
		initial_word = target_word
		letter_lock_closeup.texture = texture_opened
		
		
func animate_step(col_index: int, delta: int) -> void:
	var middle_label = labels[col_index]
	var up_label = labels_up[col_index]
	var down_label = labels_down[col_index]

	var shift_y = 18.0 * float(delta)

	for label in [middle_label, up_label, down_label]:
		label.pivot_offset = label.size * 0.5
		label.modulate.a = 0.35

	middle_label.position.y = shift_y
	up_label.position.y = shift_y
	down_label.position.y = shift_y

	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)

	for label in [middle_label, up_label, down_label]:
		tween.tween_property(label, "position:y", 0.0, 0.16)
		tween.tween_property(label, "modulate:a", 1.0, 0.16)
