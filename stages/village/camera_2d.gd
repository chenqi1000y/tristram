extends Camera2D

@export var center_position: = Vector2(460, 250)


func _process(delta: float) -> void :
	var player = get_tree().get_first_node_in_group("player")
	if player:
		global_position = lerp(global_position, lerp(center_position, player.global_position, 0.3), delta * 2)
