extends ColorRect

func fadeInCallback(fadeTime, object, method: String):
	var t = create_tween()
	t.tween_property(self, "color", Color(0, 0, 0, 0), fadeTime).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(Callable(object, method))

func fadeOutCallback(fadeTime, object, method: String):
	show()
	var t = create_tween()
	t.tween_property(self, "color", Color(0, 0, 0, 1), fadeTime).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_LINEAR)
	t.tween_callback(Callable(object, method)).set_delay(0.01)

func setClear():
	self.color = Color(0, 0, 0, 0)

func setOpaque():
	self.color = Color(0, 0, 0, 1)
