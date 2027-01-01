extends Node2D

const GUTS_IN_AIR = preload("res://content/combat/effects/GutsInAir.tscn")

var made_out: = CONST.BODY_HUMANOID
var amount: = 1
var origin_global_position: Vector2

func _ready():
	for i in (randi_range(4, 6) + amount):
		var new_gut = GUTS_IN_AIR.instantiate()
		new_gut.made_out = made_out
		$GutsSound.play()
		new_gut.position = position + Vector2.RIGHT.rotated(randf() * TAU) * (2.0 + float(amount * 2.0)) + Vector2(0, -15)
		new_gut.target_height = position.y + randf_range(-3, 1)
		get_parent().add_child(new_gut)
	queue_free()
