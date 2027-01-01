extends Stage


func _on_button_end_pressed() -> void :
	get_tree().quit()

func _on_button_continue_pressed() -> void :
	StageManager.startStage("stages/village/village")
