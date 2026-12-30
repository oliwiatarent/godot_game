extends Control

@export_group("Awakened Animation")
@export_range(0.0, 1.0) var awakened_y_min_ratio: float = 0.35
@export_range(0.0, 1.0) var awakened_y_max_ratio: float = 0.75
@export var awakened_bob_ratio: float = 0.01
@export var awakened_interval_min: float = 5.0
@export var awakened_interval_max: float = 20.0
@export var awakened_speed_min: float = 40.0
@export var awakened_speed_max: float = 60.0

@export_group("Flashing Light")
@export var morse_message: String = "SOS"
@export var morse_unit: float = 0.15
@export var message_interval: float = 1.0

@onready var main_panel: VBoxContainer = $CenterContainer/VBoxContainer/MainPanel
@onready var lobby_panel: VBoxContainer = $CenterContainer/VBoxContainer/LobbyPanel
@onready var options_panel: Control  = $CenterContainer/VBoxContainer/OptionsMenu
@onready var host_panel: VBoxContainer  = $CenterContainer/VBoxContainer/HostPanel
@onready var join_panel: VBoxContainer  = $CenterContainer/VBoxContainer/JoinPanel
@onready var panels: Array[Control] = [
	main_panel, lobby_panel, options_panel, host_panel, join_panel
]

@onready var title: TextureRect = $CenterContainer/VBoxContainer/Title
@onready var host_code_label: Label = $CenterContainer/VBoxContainer/HostPanel/CodeBar/CodeLabel
@onready var copy_code_button = $CenterContainer/VBoxContainer/HostPanel/CodeBar/CopyCodeButton
@onready var host_status_label = $CenterContainer/VBoxContainer/HostPanel/StatusLabel
@onready var join_status_label = $CenterContainer/VBoxContainer/JoinPanel/StatusLabel
@onready var continue_game_button = $CenterContainer/VBoxContainer/HostPanel/Buttons/ContinueGameButton
@onready var new_game_button = $CenterContainer/VBoxContainer/HostPanel/Buttons/NewGameButton
@onready var connect_button = $CenterContainer/VBoxContainer/JoinPanel/Buttons/ConnectButton
@onready var code_input = $CenterContainer/VBoxContainer/JoinPanel/Input/CodeInput
@onready var popup_dialog = $PopupDialog

@onready var awakened: TextureRect = $Awakened
var t_pass: Tween
var t_bob: Tween
@onready var flashing_light: TextureRect = %FlashingLight
var t_morse: Tween

const MORSE_CODE = {
	"A": ".-",    "B": "-...",  "C": "-.-.",  "D": "-..",   "E": ".",
	"F": "..-.",  "G": "--.",   "H": "....",  "I": "..",    "J": ".---",
	"K": "-.-",   "L": ".-..",  "M": "--",    "N": "-.",    "O": "---",
	"P": ".--.",  "Q": "--.-",  "R": ".-.",   "S": "...",   "T": "-",
	"U": "..-",   "V": "...-",  "W": ".--",   "X": "-..-",  "Y": "-.--",
	"Z": "--.."
}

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
	
	_start_awakened_pass()
	_start_flashing_light()

func show_panel(target_panel: Control) -> void:
	for panel in panels:
		if panel != target_panel:
			panel.visible = false
			continue
		panel.visible = true
	title.visible = target_panel in [main_panel, lobby_panel]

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

# Animation

func _start_awakened_pass() -> void:
	if not awakened:
		return
	if t_pass and t_pass.is_valid():
		t_pass.kill()
	if t_bob and t_bob.is_valid():
		t_bob.kill()
	
	var viewport_size = get_viewport_rect().size
	var go_right = randf() < 0.5
	var start_x
	var end_x
	if go_right:
		start_x = -awakened.size.x
		end_x = viewport_size.x
	else:
		start_x = viewport_size.x
		end_x = -awakened.size.x
	
	var distance = abs(end_x - start_x)
	var speed = randf_range(awakened_speed_min, awakened_speed_max)
	var duration = distance / speed
	
	var base_y = randf_range(
		viewport_size.y * awakened_y_min_ratio, viewport_size.y * awakened_y_max_ratio
	)
	var bob_amount = viewport_size.y * awakened_bob_ratio
	
	awakened.flip_h = go_right
	awakened.position = Vector2(start_x, base_y)
	
	t_pass = create_tween()
	t_pass.tween_property(awakened, "position:x", end_x, duration)
	t_pass.tween_interval(randf_range(awakened_interval_min, awakened_interval_max))
	t_pass.finished.connect(_start_awakened_pass)
	
	t_bob = create_tween().set_loops()
	t_bob.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t_bob.tween_property(awakened, "position:y", base_y - bob_amount, 3.0)
	t_bob.tween_property(awakened, "position:y", base_y + bob_amount, 3.0)

func _start_flashing_light() -> void:
	if not flashing_light:
		return
	if t_morse and t_morse.is_valid():
		t_morse.kill()
	
	var msg = morse_message.to_upper().strip_edges()
	if msg.is_empty():
		flashing_light.visible = false
		return
	t_morse = create_tween().set_loops()
	flashing_light.visible = false
	
	for c in msg:
		if c == " ":
			t_morse.tween_interval(morse_unit * 4.0)
			continue
		if not MORSE_CODE.has(c):
			continue
		
		var code = MORSE_CODE[c]
		for j in code.length():
			var time = morse_unit if code[j] == "." else morse_unit * 3.0
			t_morse.tween_callback(flashing_light.show)
			t_morse.tween_interval(time)
			t_morse.tween_callback(flashing_light.hide)
			if j < code.length() - 1:
				t_morse.tween_interval(morse_unit)
		
		t_morse.tween_interval(morse_unit * 3.0)
	
	t_morse.tween_interval(message_interval)
