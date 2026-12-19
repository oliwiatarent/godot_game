extends Area2D
class_name InteractableArea

@export_group('Interactable Area Properties')
@export var interact_distance: float = 100.0

@onready var measure_point: Marker2D = get_node_or_null("MeasurePoint")

const PLAYER_CENTER_NODE: String = "CenterPoint"

signal interacted


func _get_player_center(player: Node2D) -> Vector2:
	var center_node := player.get_node_or_null(PLAYER_CENTER_NODE)
	if center_node is Node2D:
		return center_node.global_position
	return player.global_position


func _get_measure_position() -> Vector2:
	if measure_point != null:
		return measure_point.global_position
	return global_position


func try_interact() -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return false

	var player_center := _get_player_center(player)
	var target_pos := _get_measure_position()
	var distance := target_pos.distance_to(player_center)
	#print(distance)

	if distance > interact_distance:
		return false

	interacted.emit()
	return true
