extends Node2D

signal impacted
@export var offset: = Vector2(0, -20)

func attack(target: Node2D):
	$Origin / Arrow.position = Vector2.ZERO
	$Origin / Arrow.show()
	var dist: float = $Origin.global_position.distance_to(target.global_position) * 0.0005
	var t: = create_tween()
	t.tween_property($Origin / Arrow, "global_position", target.global_position + offset, dist)
	t.tween_callback(impact.bind(target))

func impact(target: Node2D):
	$Origin / Arrow.hide()
	$Blood.modulate = CONST.VFX[target.character.made_out].color
	$Blood.global_position = target.global_position + offset
	$Blood.restart()
	$Effect.rotation = ($Origin.global_position).direction_to(target.global_position + offset).angle() + randf_range(-0.02, 0.02)
	$Effect.global_position = target.global_position + offset + Vector2.RIGHT.rotated($Effect.rotation) * -80.0
	$Effect.play("default")

	var t: = create_tween()
	$Effect.scale = Vector2(2, 2.0)
	t.tween_property($Effect, "global_position", target.global_position + offset + Vector2.RIGHT.rotated($Effect.rotation) * 50.0, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_property($Effect, "scale", Vector2(3, 0.2), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	impacted.emit()

func miss(target: Node2D):
	$Origin / Arrow.position = Vector2.ZERO
	$Origin / Arrow.show()
	var target_position = target.global_position + offset + Vector2(0, randf_range(-5, -10))
	var dir = $Origin.global_position.direction_to(target_position) * 1500.0
	var dist: float = dir.length() * 0.0005
	var target_dist: float = $Origin.global_position.distance_to(target.global_position) * 0.0005
	var t: = create_tween()
	t.tween_property($Origin / Arrow, "global_position", $Origin.global_position + dir, dist)
	t.set_parallel().tween_callback(missed_impact).set_delay(target_dist)
	t.tween_callback($Origin / Arrow.hide).set_delay(dist)

func missed_impact():
	impacted.emit()

func crit(target: Node2D):
	attack(target)
