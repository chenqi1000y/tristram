extends Node2D

signal impacted

@export var offset: = Vector2(0, 60)

func attack(enemy_targets: Array):
	$Cast.play()
	$Caster / Ember.restart()
	$Caster / Flash.restart()
	$Fireball.position = $Caster.position
	$Fireball.show()
	$Fireball / FireballEmber.emitting = true

	var left_max: = 100000.0
	var right_max: = -100000.0
	for e in enemy_targets:
		if e.global_position.x < left_max:
			left_max = e.global_position.x
		if e.global_position.x > right_max:
			right_max = e.global_position.x
	var target_position = Vector2(lerp(left_max, right_max, 0.5), get_parent().group.global_position.y + 26)
	var dist: float = $Fireball.global_position.distance_to(target_position) * 0.001
	var t: = create_tween()
	t.set_parallel().tween_property($Fireball, "global_position:x", target_position.x, dist)
	t.tween_property($Fireball, "global_position:y", $Fireball.global_position.y + 5, dist * 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	t.tween_property($Fireball, "global_position:y", target_position.y, dist * 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO).set_delay(dist * 0.5)
	t.tween_callback(impact.bind(target_position)).set_delay(dist)

func impact(target_position):
	$Impact.play()
	$Fireball / FireballEmber.emitting = false
	$TargetPosition.global_position = target_position
	$TargetPosition / ImpactFire.restart()
	$TargetPosition / Groundflame.restart()
	$TargetPosition / Ember.restart()
	$TargetPosition / Ember2.restart()
	$TargetPosition / ImpactCorona.restart()
	var t: = create_tween()
	$TargetPosition / Spotlight.self_modulate.a = 0.0
	t.set_parallel().tween_property($TargetPosition / Spotlight, "self_modulate:a", 1.0, 0.05)
	t.tween_property($TargetPosition / Spotlight, "self_modulate:a", 0.0, 0.85).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO).set_delay(0.05)
	t.tween_callback($Fireball.hide).set_delay(0.15)
	impacted.emit()
