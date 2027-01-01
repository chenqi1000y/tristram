extends Node2D

func _ready():
	Engine.time_scale = 8.0

func _physics_process(delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var new_pool = preload("res://content/dungeon/gold/CoinExplosion.tscn").instantiate()
		new_pool.position = round(get_local_mouse_position() + Vector2(randf_range(0, 3), 0.0).rotated(randf_range(0, TAU)))
		new_pool.set_value(randi_range(1, 10))
		add_child(new_pool)
