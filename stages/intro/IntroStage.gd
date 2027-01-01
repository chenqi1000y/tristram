extends Stage

func beforeStart():
	self.fadeInTime = 0.0
	self.fadeOutTime = 0.2

func end_animation():
	finishStage()

func finishStage():
	emit_signal("request_end")
