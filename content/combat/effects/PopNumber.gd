extends Node2D

var floating_text: FloatingText

func _ready() -> void :
	var label: = $Label
	if floating_text.icon:
		$Icon.show()
		$Icon.texture = floating_text.icon
		label.hide()
		label = $LabelWithIcon
		label.show()
	position += floating_text.node.get_global_transform_with_canvas().origin + floating_text.offset
	label.modulate = floating_text.color
	modulate.a = 0.0
	label.text = floating_text.text
	label.add_theme_font_size_override("font_size", floating_text.text_size)
	scale = Vector2(7.0, 10.0) if floating_text.is_critical else Vector2(3.0, 3.0)
	var target_rotation = randf_range(-2.3, 2.3) if floating_text.is_critical else randf_range(-0.3, 0.3)
	rotation = target_rotation
	var t: = create_tween()
	t.set_parallel().tween_property(self, "position:y", position.y + randf_range(-35, -55), 1.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	if floating_text.is_critical:
		t.tween_property(self, "scale", Vector2.ONE * 1.5, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
		t.tween_callback($Crit.restart).set_delay(0.1)
		t.tween_property(self, "scale", Vector2.ONE, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC).set_delay(0.6)
		t.tween_property(self, "rotation", - target_rotation * 0.5, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
		t.tween_property(self, "rotation", target_rotation * 0.2, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC).set_delay(0.3)
		t.tween_property(self, "rotation", 0.0, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC).set_delay(0.6)
	else:
		t.tween_property(self, "scale", Vector2.ONE, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
		t.tween_property(self, "rotation", 0.0, 2.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	t.tween_property(self, "position:x", position.x + randf_range(-25, 25), 1.5).set_ease(Tween.EASE_OUT).set_trans((Tween.TRANS_EXPO))
	t.tween_property(self, "modulate", Color(1.6, 1.6, 1.6, 1.0), 0.2)
	t.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.4).set_delay(0.2)
	t.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.4).set_delay(1.2)
	t.tween_callback(queue_free).set_delay(1.5)
