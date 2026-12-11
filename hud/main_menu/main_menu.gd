extends Control

@onready var main_panel: VBoxContainer = $CenterContainer/MainPanel
@onready var lobby_panel: VBoxContainer = $CenterContainer/LobbyPanel
@onready var options_panel = $CenterContainer/OptionsMenu
@onready var host_panel = $CenterContainer/HostPanel
@onready var join_panel = $CenterContainer/JoinPanel
@onready var panels: Array[Control] = [
	main_panel, lobby_panel, options_panel, host_panel, join_panel
]

@onready var host_code_label = $CenterContainer/HostPanel/CodeBar/CodeLabel
@onready var copy_code_button = $CenterContainer/HostPanel/CodeBar/CopyCodeButton
@onready var host_status_label = $CenterContainer/HostPanel/StatusLabel
@onready var join_status_label = $CenterContainer/JoinPanel/StatusLabel
@onready var continue_game_button = $CenterContainer/HostPanel/Buttons/ContinueGameButton
@onready var new_game_button = $CenterContainer/HostPanel/Buttons/NewGameButton
@onready var connect_button = $CenterContainer/JoinPanel/Buttons/ConnectButton
@onready var code_input = $CenterContainer/JoinPanel/Input/CodeInput
@onready var popup_dialog = $PopupDialog

func _ready() -> void:
	show_panel(main_panel)
	
	MultiplayerManager.connection_succeeded.connect(_on_connection_succeeded)
	MultiplayerManager.connection_failed.connect(_on_connection_failed)
	MultiplayerManager.connection_started.connect(_on_connection_started)
	MultiplayerManager.player_connected.connect(_on_player_connected)
	MultiplayerManager.player_disconnected.connect(_on_player_disconnected)
	MultiplayerManager.host_code_received.connect(_on_host_code_received)
	MultiplayerManager.api_error.connect(_on_api_error)
	
	options_panel.closed.connect(_on_options_closed)
	
	if MultiplayerManager.last_disconnect_reason != "":
		popup_dialog.title = "Disconnected"
		popup_dialog.dialog_text = MultiplayerManager.last_disconnect_reason
		popup_dialog.popup_centered()
		MultiplayerManager.last_disconnect_reason = ""

func show_panel(target_panel: Control) -> void:
	for panel in panels:
		if panel != target_panel:
			panel.visible = false
			continue
		panel.visible = true

func reset_host_ui():
	host_status_label.text = "Awaiting server response..."
	continue_game_button.disabled = true
	new_game_button.disabled = true
	copy_code_button.visible = false
	continue_game_button.visible = GameState.has_save_file()

func unlock_join_ui():
	connect_button.disabled = false
	code_input.editable = true
	connect_button.text = "Connect"

func reset_join_ui():
	unlock_join_ui()
	join_status_label.text = "Join game"

# Main Panel

func _on_play_button_pressed() -> void:
	show_panel(lobby_panel)

func _on_options_button_pressed() -> void:
	options_panel._update_ui_state()
	show_panel(options_panel)

func _on_options_closed() -> void:
	show_panel(main_panel)

func _on_quit_button_pressed() -> void:
	get_tree().quit()

# Lobby Panel

func _on_host_button_pressed() -> void:
	show_panel(host_panel)
	reset_host_ui()
	MultiplayerManager.host_game_with_code()

func _on_join_button_pressed() -> void:
	show_panel(join_panel)

func _on_lobby_back_button_pressed() -> void:
	show_panel(main_panel)

# Host Panel

func _on_continue_game_button_pressed() -> void:
	if GameState.load_game() == OK:
		MultiplayerManager.start_multiplayer_game()
	else:
		host_status_label.text = "Failed to load save file."

func _on_new_game_button_pressed() -> void:
	GameState.reset_state()
	MultiplayerManager.start_multiplayer_game()

func _on_cancel_host_button_pressed() -> void:
	MultiplayerManager.close_game()
	reset_host_ui()
	show_panel(lobby_panel)

# Join Panel

func _on_connect_button_pressed() -> void:
	var code = code_input.text.strip_edges().to_upper()
	
	if code.is_empty():
		join_status_label.text = "Please enter a code."
		return
	
	var regex = RegEx.new()
	regex.compile("^[A-Z0-9]+$")
	if code.length() != 6 or not regex.search(code):
		join_status_label.text = "Code must be 6 characters long and contain no special characters."
		return
	
	join_status_label.text = "Connecting..."
	connect_button.disabled = true
	MultiplayerManager.join_game_with_code(code)

func _on_join_back_button_pressed() -> void:
	MultiplayerManager.close_game()
	reset_join_ui()
	show_panel(lobby_panel)

# Signals

func _on_connection_started() -> void:
	join_status_label.text = "Connecting to host..."

func _on_connection_succeeded() -> void:
	join_status_label.text = "Connected. Waiting for host to start..."
	connect_button.text = "Connected"
	connect_button.disabled = true
	code_input.editable = false

func _on_connection_failed(reason: String) -> void:
	join_status_label.text = reason
	unlock_join_ui()

func _on_host_code_received(code: String) -> void:
	host_code_label.text = "Room code: " + code
	host_status_label.text = "Waiting for player..."
	copy_code_button.visible = true

func _on_api_error(reason: String) -> void:
	host_status_label.text = reason
	join_status_label.text = reason
	unlock_join_ui()

func _on_player_connected() -> void:
	if multiplayer.is_server():
		host_status_label.text = "Player connected. Ready to start."
		continue_game_button.disabled = false
		new_game_button.disabled = false
	else:
		join_status_label.text = "Connected. Waiting for host to start..."

func _on_player_disconnected() -> void:
	if multiplayer.is_server():
		host_status_label.text = "Player left. Room is open again."
		continue_game_button.disabled = true
		new_game_button.disabled = true

func _on_copy_code_button_pressed() -> void:
	if MultiplayerManager.current_code == "":
		return
	DisplayServer.clipboard_set(MultiplayerManager.current_code)

func _on_connection_lost(reason: String) -> void:
	popup_dialog.dialog_title = "Disconnected"
	popup_dialog.dialog_text = reason
	popup_dialog.popup_centered()
