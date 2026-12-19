extends Node

@onready var player = $Player
@onready var animated_sprite = $Player/Animation

const SAM = 1

const game_intro = preload("res://hud/game_intro/game_intro.tscn")

const sam_room_1 = preload("res://rooms/sam_room_1/sam_room_1.tscn")
const ellie_room_1 = preload("res://rooms/ellie_room_1/ellie_room_1.tscn")

const sam_room_2 = preload("res://rooms/sam_room_2/sam_room_2.tscn")
const ellie_room_2 = preload("res://rooms/ellie_room_2/ellie_room_2.tscn")

const ellie_frames = preload("res://players/ellie_frames.tres")

var spawn_point_prefix = 'SpawnPoint'

func _ready() -> void:
	var instance = null
	var saved_room_path = GameState.get_player_scene()
	
	if multiplayer.get_unique_id() == SAM:
		DisplayServer.window_set_title('Under The Sea - Sam (Host)')
		if saved_room_path != "" and saved_room_path != GameStateData.DEFAULT_SCENE:
			instance = load(saved_room_path).instantiate()
		else:
			instance = sam_room_1.instantiate()
			GameState.set_player_scene(sam_room_1.resource_path)
	else:
		DisplayServer.window_set_title('Under The Sea - Ellie (Guest)')
		animated_sprite.sprite_frames = ellie_frames
		if saved_room_path != "" and saved_room_path != GameStateData.DEFAULT_SCENE:
			instance = load(saved_room_path).instantiate()
		else:
			instance = ellie_room_1.instantiate()
			GameState.set_player_scene(ellie_room_1.resource_path)
	
	instance.main_controller = self
	add_child(instance)
	move_child(instance, 1)
	
	var saved_pos = GameState.get_player_position()
	if saved_pos == null:
		change_player_position(instance, 'Initial')
	else:
		player.global_position = saved_pos
		player.update_perspective_scale()
	
	var intro_should_play = not GameState.get_flag("intro_watched")
	var intro: CanvasLayer = game_intro.instantiate()
	add_child(intro)
	intro.play_intro(intro_should_play, MultiplayerManager.is_host())


func change_room(room_name, suffix = null) -> void:
	for child in get_children():
		if "Room" in child.name:
			child.queue_free()
	
	var new_room_path = "res://rooms/" + room_name + "/" + room_name + ".tscn"
	var new_room = load(new_room_path)
	
	if new_room:
		var instance = new_room.instantiate()
		instance.main_controller = self
		add_child(instance)
		move_child(instance, 1)
		
		change_player_position(instance, suffix)
		
		GameState.set_player_scene(new_room_path)
		GameState.set_player_position(player.global_position)


func change_player_position(instance, suffix = null):
	var spawn_point_name
	if suffix:
		spawn_point_name = spawn_point_prefix + suffix
	else:
		spawn_point_name = spawn_point_prefix
	
	if instance.has_node(spawn_point_name):
		var spawn_node = instance.get_node(spawn_point_name)
		player.global_position = spawn_node.global_position
