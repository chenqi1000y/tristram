extends Node2D

@export var offset: = Vector2(0, -20)
@export var extra_scale: = 1.0

func attack(target: Node2D):
	$Effect.show()
	$Blood.modulate = CONST.VFX[target.character.made_out].color
	$Blood.global_position = target.global_position + offset
	$Blood.restart()
	$Effect.rotation = (global_position + offset).direction_to(target.global_position + offset).angle() + randf_range(-0.02, 0.02)
	$Effect.global_position = target.global_position + offset + Vector2.RIGHT.rotated($Effect.rotation) * -80.0
	$Effect.play("default")

	var t: = create_tween()
	$Effect.scale = Vector2(2.0 * scale.x, 2.0) * extra_scale
	t.tween_property($Effect, "global_position", target.global_position + offset + Vector2.RIGHT.rotated($Effect.rotation) * 50.0, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_property($Effect, "scale", Vector2(3 * scale.x, 0.2) * extra_scale, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)

func miss(target: Node2D):
	pass

func crit(target: Node2D):
	attack(target)
