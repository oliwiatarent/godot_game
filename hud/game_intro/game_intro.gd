extends CanvasLayer

signal intro_finished

@export var intro_data: GameIntroData
@export var end_delay: float = 4.0

@onready var story_label: RichTextLabel = %StoryLabel
@onready var text_clip_area: Control = %TextClipArea

var _char_progress: float = 0.0
var _total_chars: int = 0
var _ending: bool = false
var _finishing: bool = false
var _is_speed_button_held: bool = false
var _walking_blocked: bool = false

func _ready() -> void:
	hide()
	set_process(false)

func _exit_tree() -> void:
	_set_walking_blocked(false)

func play_intro(should_play: bool = true, is_host: bool = true) -> void:
	if not should_play or not intro_data:
		intro_finished.emit()
		queue_free()
		return
	
	_set_walking_blocked(true)
	
	story_label.text = intro_data.host_story_text if is_host else intro_data.client_story_text
	story_label.visible_characters = 0
	story_label.position.y = text_clip_area.size.y * 0.5
	_char_progress = 0.0
	_ending = false
	_finishing = false
	
	show()
	_total_chars = story_label.get_total_character_count()
	set_process(true)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("intro_skip"):
		_finish()
		return
	
	var is_fast = Input.is_action_pressed("intro_speed_up") or _is_speed_button_held
	var speed = intro_data.fast_scroll_multiplier if is_fast else 1.0
	
	if story_label.visible_characters < _total_chars:
		_char_progress += intro_data.chars_per_second * speed * delta
		story_label.visible_characters = int(_char_progress)
	
	story_label.position.y -= intro_data.base_scroll_speed * speed * delta
	
	if story_label.visible_characters >= _total_chars and not _ending:
		_ending = true
		await get_tree().create_timer(end_delay).timeout
		_finish()

func _finish() -> void:
	if _finishing:
		return
	_finishing = true
	set_process(false)
	
	var tween := create_tween().set_parallel(true)
	tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	for child in get_children():
		tween.tween_property(child, "modulate:a", 0.0, 0.5)
	await tween.finished
	
	GameState.set_flag("intro_watched", true)
	if GameState.autosave_enabled:
		GameState.save_game()
	
	_set_walking_blocked(false)
	intro_finished.emit()
	queue_free()

func _set_walking_blocked(blocked: bool) -> void:
	if _walking_blocked == blocked:
		return
	_walking_blocked = blocked
	if blocked:
		EventBus.disable_walking.emit()
	else:
		EventBus.enable_walking.emit()

func _on_speed_up_button_button_down() -> void:
	_is_speed_button_held = true

func _on_speed_up_button_button_up() -> void:
	_is_speed_button_held = false

func _on_skip_button_pressed() -> void:
	_ending = true
	_finish()
