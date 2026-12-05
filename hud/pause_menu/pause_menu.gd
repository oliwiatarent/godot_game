extends CanvasLayer

@onready var pause_container = $PauseContainer
@onready var options_menu = $OptionsMenu
@onready var save_button = %SaveButton
@onready var load_button = %LoadButton


func _ready():
	hide_pause_menu()
	options_menu.closed.connect(_on_options_closed)
	_update_game_state_buttons()


func _update_game_state_buttons() -> void:
	var is_host = MultiplayerManager.is_host()
	save_button.visible = is_host
	load_button.visible = is_host
	if is_host:
		load_button.disabled = not FileAccess.file_exists(GameState.SAVE_LOCATION)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		

#func _notification(what):
	#match what:
		#NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			#if not get_tree().paused:
				#toggle_pause()


func toggle_pause():
	var is_paused = get_tree().paused
	
	if is_paused:
		if options_menu.visible:
			options_menu.hide()
			pause_container.show()
		hide_pause_menu()
	else:
		show_pause_menu()


func show_pause_menu():
	_update_game_state_buttons()
	get_tree().paused = true
	show()


func hide_pause_menu():
	get_tree().paused = false
	hide()


func _on_resume_pressed() -> void:
	hide_pause_menu()


func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().quit()


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	MultiplayerManager.close_game()
	get_tree().change_scene_to_file("res://hud/main_menu/main_menu.tscn")


func _on_options_pressed() -> void:
	options_menu._update_ui_state()
	
	pause_container.hide()
	options_menu.show()


func _on_options_closed() -> void:
	options_menu.hide()
	pause_container.show()


func _on_save_button_pressed() -> void:
	if not MultiplayerManager.is_host():
		return
	if GameState.save_game() == OK:
		load_button.disabled = false


func _on_load_button_pressed() -> void:
	if not MultiplayerManager.is_host():
		return
	if GameState.load_game() == OK:
		hide_pause_menu()
		MultiplayerManager.load_synced_game_state(GameState.save_data)
