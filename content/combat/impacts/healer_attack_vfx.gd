extends Node2D

@export var offset: = Vector2(0, -24)

func attack(target: Node2D):
	$Caster / Impact.modulate.a = 1.0
	$Caster / Impact.restart()
	var t: = create_tween()
	t.set_parallel().tween_property($Caster / Origin, "self_modulate:a", 1.0, 0.05)
	t.tween_property($Caster / Origin, "self_modulate:a", 0.0, 0.85).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO).set_delay(0.05)
	t.tween_callback(impact.bind(target)).set_delay(0.15)

func impact(target):
	$TargetPosition / Impact.modulate.a = 1.0
	var t: = create_tween()
	t.tween_property($TargetPosition / Spotlight, "self_modulate:a", 1.0, 0.05)
	t.tween_property($TargetPosition / Spotlight, "self_modulate:a", 0.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	$TargetPosition.global_position = target.global_position + offset
	$TargetPosition / Impact.restart()
	$TargetPosition / ImpactCorona.restart()

func miss(target):
	$Caster / Impact.modulate.a = 0.3
	$Caster / Impact.restart()
	var t: = create_tween()
	t.tween_callback(miss_impact.bind(target)).set_delay(0.15)

func miss_impact(target):
	$TargetPosition.global_position = target.global_position + offset
	$TargetPosition / Impact.modulate.a = 0.3
	$TargetPosition / Impact.restart()

func crit(target: Node2D):
	pass
