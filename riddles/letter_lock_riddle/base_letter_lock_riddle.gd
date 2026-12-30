extends CanvasLayer
class_name BaseLetterLockRiddle

@export_group('Lock Riddle Properties')
@export var column_count: int = 6
@export var size: Vector2 = Vector2(120, 85)
@export var button_size: Vector2 = Vector2(92, 60)
@export var h_separation: int = 25
@export var button_h_separation: int = 50
@export var font_size: int = 40

@onready var close_button = $CloseButton

signal riddle_closed

const FONT_BOLD: Font = preload("res://assets/fonts/Boldonse-Regular.ttf")


func _ready():
	close_button.pressed.connect(_on_close_button_pressed)
	
	
func generate_label(container, array, color = Color(0, 0, 0, 1)):
	var label = Label.new()
	label.custom_minimum_size = size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override('font_color', color)
	label.add_theme_font_size_override('font_size', font_size)
	label.add_theme_font_override("font", FONT_BOLD)
	container.add_child(label)
	array.append(label)
	
	
func _on_close_button_pressed() -> void:
	riddle_closed.emit()
