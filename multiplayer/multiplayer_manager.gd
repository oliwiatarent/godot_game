extends Node

signal connection_failed(reason: String)
signal connection_started
signal connection_succeeded
signal host_code_received(code: String)
signal api_error(reason: String)
signal player_connected
signal player_disconnected

@export var voice_chat: PackedScene

@onready var heartbeat_timer = $HeartbeatTimer

const RELAY_URL = "http://127.0.0.1:8000"

var is_game_started: bool = false
var current_code: String = ""
var last_disconnect_reason = ""

var host_http: HTTPRequest
var join_http: HTTPRequest
var update_http: HTTPRequest
var heartbeat_http: HTTPRequest

var drawer_peer_id: int = 1 # tylko host może rysować
var vc: Node = null

func _ready() -> void:
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	
	host_http = _create_http_request(_on_host_request_completed)
	join_http = _create_http_request(_on_join_request_completed)
	update_http = _create_http_request()
	heartbeat_http = _create_http_request()

func _create_http_request(callback: Callable = Callable()) -> HTTPRequest:
	var req = HTTPRequest.new()
	add_child(req)
	if callback.is_valid():
		req.request_completed.connect(callback)
	return req

func _setup_voice_chat(is_client: bool) -> void:
	if vc:
		vc.queue_free()
	vc = voice_chat.instantiate()
	add_child(vc)
	vc.setup_audio(multiplayer.get_unique_id(), is_client)

func _cleanup_network() -> void:
	current_code = ""
	is_game_started = false
	heartbeat_timer.stop()
	
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
	if vc:
		vc.queue_free()
		vc = null

# Network

func host_game() -> Error:
	_cleanup_network()
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(0, 1)
	if error != OK:
		return error
	
	multiplayer.multiplayer_peer = peer
	_setup_voice_chat(false)
	return OK

func join_game(ip: String, port: int) -> Error:
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(ip, port)
	if error != OK:
		return error
	
	multiplayer.multiplayer_peer = peer
	_setup_voice_chat(true)
	
	connection_started.emit()
	return OK

func start_multiplayer_game() -> void:
	if multiplayer.is_server():
		is_game_started = true
		_rpc_load_game_state.rpc(GameState.save_data.to_dict())

func close_game() -> void:
	if not current_code.is_empty():
		if multiplayer.multiplayer_peer and multiplayer.is_server():
			update_http.request(RELAY_URL + "/close/" + current_code, [], HTTPClient.METHOD_DELETE)
		elif not is_network_active():
			update_http.request(RELAY_URL + "/leave/" + current_code, [], HTTPClient.METHOD_POST)
	
	_cleanup_network()

func load_synced_game_state(state_data: GameStateData) -> void:
	if not is_host() or state_data == null:
		return
	var state_data_dict = state_data.to_dict()
	if is_network_active():
		_rpc_load_game_state.rpc(state_data_dict)
	else:
		_rpc_load_game_state(state_data_dict)

func send_message(text: String) -> void:
	receive_message.rpc(multiplayer.get_unique_id(), text)

func is_network_active() -> bool:
	return multiplayer.has_multiplayer_peer() and \
		   multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func is_player_drawing() -> bool:
	if not is_network_active():
		return true
	return multiplayer.get_unique_id() == drawer_peer_id

func is_host() -> bool:
	return not multiplayer.has_multiplayer_peer() or multiplayer.is_server()

# Session codes

func host_game_with_code() -> void:
	GameState.save_data = GameStateData.new()
	
	var err = host_game()
	if err != OK:
		api_error.emit("ENet error: %d" % err)
		return
	
	var port = multiplayer.multiplayer_peer.host.get_local_port()
	var body = JSON.stringify({"port": port})
	var headers = ["Content-Type: application/json"]
	host_http.request(RELAY_URL + "/host", headers, HTTPClient.METHOD_POST, body)

func join_game_with_code(code: String) -> void:
	current_code = code.to_upper()
	join_http.request(RELAY_URL + "/join/" + current_code, [], HTTPClient.METHOD_GET)

# Game state

func request_host_save() -> void:
	if is_host():
		GameState.save_game()
	elif is_network_active():
		_rpc_request_save.rpc_id(1)

func sync_client_position(pos: Vector2) -> void:
	if not is_host() and is_network_active():
		_rpc_update_client_position.rpc_id(1, pos)

func sync_client_scene(scene_path: String) -> void:
	if not is_host() and is_network_active():
		_rpc_update_client_scene.rpc_id(1, scene_path)

func sync_client_inventory(item_ids: Array) -> void:
	if not is_host() and is_network_active():
		_rpc_update_client_inventory.rpc_id(1, item_ids)

func sync_flag(scope: String, flag_name: String, value: Variant) -> void:
	if not is_network_active():
		return
	if is_host():
		if scope == "shared":
			_rpc_apply_flag.rpc(scope, flag_name, value)
	else:
		_rpc_request_flag.rpc_id(1, scope, flag_name, value)

func sync_room_state(scope: String, room_id: String, key: String, value: Variant) -> void:
	if not is_network_active():
		return
	if is_host():
		if scope == "shared":
			_rpc_apply_room_state.rpc(scope, room_id, key, value)
	else:
		_rpc_request_room_state.rpc_id(1, scope, room_id, key, value)

# Callbacks

@rpc("any_peer", "reliable")
func _rpc_request_save() -> void:
	if MultiplayerManager.is_host():
		GameState.save_game()

@rpc("authority", "call_local", "reliable")
func _rpc_load_game_state(state_data_dict: Dictionary) -> void:
	get_tree().paused = false
	var scene_path = GameStateData.DEFAULT_SCENE
	
	if not is_host():
		GameState.apply_remote_state(state_data_dict)
	
	if ResourceLoader.exists(scene_path):
		var current = get_tree().current_scene
		if current != null and current.scene_file_path == scene_path:
			get_tree().reload_current_scene()
		else:
			get_tree().change_scene_to_file(scene_path)
		await get_tree().scene_changed
		GameState.game_loaded.emit()
	else:
		push_error("Multiplayer Manager: Scene '" + scene_path + "' not found")

@rpc("any_peer", "reliable")
func receive_message(_sender_id: int, message: String) -> void:
	var parts = message.split(";")
	if parts.size() == 2:
		var message_name = parts[0]
		var message_text = parts[1]
		
		if message_name == 'CommunicationRiddle':
			EventBus.communication_riddle.emit(message_text)

@rpc("any_peer", "reliable")
func _rpc_update_client_position(pos: Vector2) -> void:
	if multiplayer.is_server():
		GameState.save_data.player_positions["client"] = pos

@rpc("any_peer", "reliable")
func _rpc_update_client_scene(scene_path: String) -> void:
	if multiplayer.is_server():
		GameState.save_data.player_scenes["client"] = scene_path

@rpc("any_peer", "reliable")
func _rpc_update_client_inventory(item_ids: Array) -> void:
	if multiplayer.is_server():
		GameState.save_data.player_inventories["client"] = item_ids.duplicate(true)

@rpc("authority", "reliable")
func _rpc_apply_flag(scope: String, flag_name: String, value: Variant) -> void:
	if not GameState.save_data.puzzle_flags.has(scope):
		GameState.save_data.puzzle_flags[scope] = {}
	GameState.save_data.puzzle_flags[scope][flag_name] = value

@rpc("any_peer", "reliable")
func _rpc_request_flag(scope: String, flag_name: String, value: Variant) -> void:
	if not is_host():
		return
	GameState.set_flag(flag_name, value, scope)

@rpc("any_peer", "reliable")
func _rpc_request_room_state(scope: String, room_id: String, key: String, value: Variant) -> void:
	if not is_host():
		return
	GameState.set_room_state(room_id, key, value, scope)

@rpc("authority", "reliable")
func _rpc_apply_room_state(scope: String, room_id: String, key: String, value: Variant) -> void:
	if not GameState.save_data.rooms_state.has(scope):
		GameState.save_data.rooms_state[scope] = {}
	if not GameState.save_data.rooms_state[scope].has(room_id):
		GameState.save_data.rooms_state[scope][room_id] = {}
	GameState.save_data.rooms_state[scope][room_id][key] = value

# Signals

func _on_connection_failed() -> void:
	_cleanup_network()
	connection_failed.emit("Could not connect to server.")

func _on_connected_to_server() -> void:
	connection_succeeded.emit()

func _on_server_disconnected() -> void:
	_cleanup_network()
	last_disconnect_reason = "Host closed the game."
	get_tree().paused = false
	get_tree().change_scene_to_file("res://hud/main_menu/main_menu.tscn")

func _on_host_request_completed(
	_result: int, 
	response_code: int, 
	_headers: PackedStringArray, 
	body: PackedByteArray
) -> void:
	if response_code == 200:
		var json = JSON.parse_string(body.get_string_from_utf8())
		current_code = json["code"]
		host_code_received.emit(json["code"])
		heartbeat_timer.start()
	else:
		_cleanup_network()
		api_error.emit("Failed to register host.")

func _on_join_request_completed(
	_result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	if response_code == 200:
		var json = JSON.parse_string(body.get_string_from_utf8())
		var ip = json["ip_address"]
		var port = json["port"]
		var err = join_game(ip, port)
		if err != OK:
			_cleanup_network()
			connection_failed.emit("ENet client error: %s" % error_string(err))
		return
	
	_cleanup_network()
	if response_code == 403:
		api_error.emit("Room is full.")
	elif response_code == 404:
		api_error.emit("Wrong code.")
	else:
		api_error.emit("Connection timed out.")

func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server() and is_game_started:
		_rpc_load_game_state.rpc_id(id, GameState.save_data.to_dict())
	player_connected.emit()

func _on_peer_disconnected(_id: int) -> void:
	if multiplayer.is_server() and not current_code.is_empty():
		update_http.request(RELAY_URL + "/leave/" + current_code, [], HTTPClient.METHOD_POST)
		player_disconnected.emit()

func _on_heartbeat_timer_timeout() -> void:
	if multiplayer.is_server() and not current_code.is_empty():
		heartbeat_http.request(RELAY_URL + "/heartbeat/" + current_code, [], HTTPClient.METHOD_POST)
