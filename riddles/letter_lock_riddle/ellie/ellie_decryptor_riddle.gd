extends BaseLetterLockRiddle
class_name DecryptorRiddle

@onready var symbols_row = $SymbolsRow
@onready var letters_row = $ButtonsLettersRow

var column_symbol_sets: Array[Array] = [
	[preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_rib_eye_decoy1.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_rib_eye.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_rib_eye_decoy2.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_rib_eye_decoy3.png")],
	[preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_tentacle_spiral_decoy1.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_tentacle_spiral.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_tentacle_spiral_decoy2.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_tentacle_spiral_decoy3.png")],
	[preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_spine_decoy1.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_spine_decoy2.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_spine.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_spine_decoy3.png")],
	[preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_claws.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_claws_decoy1.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_claws_decoy2.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_claws_decoy3.png")],
	[preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_sucker_decoy1.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_sucker_decoy2.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_sucker_decoy3.png"), preload("res://assets/rooms/Ellie_room_2/symbols/sym_ellie_sucker.png")]
]
var column_letter_sets = ['LTFI', 'AEOU', 'BPRK', 'CGQD', 'XZNS']

var symbol_indices: Array[int] = []
var letter_indices: Array[int] = []
var symbol_buttons: Array[TextureButton] = []
var letter_labels: Array[Label] = []


func _ready() -> void:
	super._ready()
	setup_columns()
	init_states()
	refresh_all()


func setup_columns() -> void:
	symbols_row.add_theme_constant_override("separation", h_separation)
	letters_row.add_theme_constant_override("separation", button_h_separation)

	for i in range(column_count):
		generate_symbol_button(i)
		generate_label(letters_row, letter_labels, Color('#7C4700'))


func init_states() -> void:
	symbol_indices.resize(column_count)
	symbol_indices.fill(0)

	letter_indices.resize(column_count)
	letter_indices.fill(0)


func get_column_symbols(col) -> Array:
	var index = col % column_symbol_sets.size()
	var symbols = column_symbol_sets[index]
	return symbols if symbols is Array else []


func get_column_letters(col) -> String:
	var index = col % column_letter_sets.size()
	var chars = column_letter_sets[index]
	return chars if chars.length() > 0 else 'A'


func _on_column_button_pressed(col) -> void:
	var col_symbols = get_column_symbols(col)
	if not col_symbols.is_empty():
		symbol_indices[col] = posmod(symbol_indices[col] + 1, col_symbols.size())

	var col_letters = get_column_letters(col)
	letter_indices[col] = posmod(letter_indices[col] + 1, col_letters.length())

	refresh_column(col)
	animate_column(col)


func refresh_column(col: int) -> void:
	var col_symbols = get_column_symbols(col)
	if not col_symbols.is_empty():
		var sym_index = symbol_indices[col]
		symbol_buttons[col].texture_normal = col_symbols[sym_index]
	else:
		symbol_buttons[col].texture_normal = null

	var col_letters = get_column_letters(col)
	var letter_index = letter_indices[col]
	letter_labels[col].text = col_letters[letter_index]


func refresh_all() -> void:
	for col in range(column_count):
		refresh_column(col)
	

func generate_symbol_button(i):
	var symbol_button = TextureButton.new()
	symbol_button.custom_minimum_size = button_size
	symbol_button.ignore_texture_size = true
	symbol_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	symbol_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	symbol_button.pressed.connect(_on_column_button_pressed.bind(i))
	symbols_row.add_child(symbol_button)
	symbol_buttons.append(symbol_button)
	
	
func animate_column(col: int) -> void:
	var symbol_button = symbol_buttons[col]
	var lbl := letter_labels[col]

	symbol_button.pivot_offset = symbol_button.size * 0.5
	lbl.pivot_offset = lbl.size * 0.5

	symbol_button.modulate.a = 0.25
	symbol_button.scale = Vector2(0.85, 0.85)
	lbl.modulate.a = 0.25
	lbl.scale = Vector2(0.85, 0.85)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)

	tween.tween_property(symbol_button, "modulate:a", 1.0, 0.18)
	tween.tween_property(symbol_button, "scale", Vector2.ONE, 0.22)
	tween.tween_property(lbl, "modulate:a", 1.0, 0.18)
	tween.tween_property(lbl, "scale", Vector2.ONE, 0.22)
