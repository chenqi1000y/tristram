extends Stage

func _enter_tree():
	Data.apply("game.phase", CONST.PHASE_START)

func _ready():
	$Subtitles / ColorRect.show()

func _on_close_button_pressed():
	GameWorld.prepare_clean_data()
	Audio.sound("ui_start_sound")
	StageManager.startStage("stages/village/village")
	%CloseButton.hide()
