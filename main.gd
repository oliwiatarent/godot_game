extends Node

@onready var animated_sprite = $Player/Animation

const SAM = 1

const game_intro = preload("res://hud/game_intro/game_intro.tscn")

const sam_room_1 = preload("res://rooms/sam_room_1/sam_room_1.tscn")
const ellie_room_1 = preload("res://rooms/ellie_room_1/ellie_room_1.tscn")

const ellie_frames = preload("res://players/ellie_frames.tres")

func _ready() -> void:
	var instance = null
	if multiplayer.get_unique_id() == SAM:
		instance = sam_room_1.instantiate()
		DisplayServer.window_set_title('Under The Sea - Sam (Host)')
	else:
		animated_sprite.sprite_frames = ellie_frames
		instance = ellie_room_1.instantiate()
		DisplayServer.window_set_title('Under The Sea - Ellie (Guest)')
	
	add_child(instance)
	move_child(instance, 1)
	
	var intro_should_play = not GameState.get_flag("intro_watched")
	var intro: CanvasLayer = game_intro.instantiate()
	add_child(intro)
	intro.play_intro(intro_should_play, MultiplayerManager.is_host())
