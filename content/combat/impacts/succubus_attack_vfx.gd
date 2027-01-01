extends Node2D

signal impacted

@export var play_sound: = true

@onready var impacts: = get_children()

func attack(enemy_targets: Array):
	if play_sound:
		$WhipSound.play()
	var delay: = 0.0
	for i in enemy_targets.size():
		impacts[i].scale = Vector2.ONE
		impacts[i].show()
		impacts[i].rotation = randf_range(-0.15, 0.15)
		impacts[i].global_position.y = enemy_targets[i].global_position.y - 25
		var t: = create_tween()
		t.tween_interval(delay)
		t.tween_property(impacts[i], "global_position:x", enemy_targets[i].global_position.x - 30, 0.35).from(enemy_targets[i].global_position.x + 20.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		t.set_parallel().tween_property(impacts[i], "scale", Vector2(3, 1.5) * randf_range(0.8, 1.1), 0.3).from(Vector2(1.5, 2.5) * randf_range(0.8, 1.1)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		t.tween_property(impacts[i], "modulate:a", 1, 0.2).from(0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
		t.tween_property(impacts[i], "modulate:a", 0, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		t.tween_callback(impacts[i].hide).set_delay(0.35)
		delay += randf_range(0.03, 0.07)
	impacted.emit()

func miss():
	pass

func crit(enemy_targets):
	attack(enemy_targets)
