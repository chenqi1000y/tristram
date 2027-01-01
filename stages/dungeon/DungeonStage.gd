extends Stage

func beforeStart():
	Data.listen(self, "game.phase")
	$Canvas / CheatPanel.visible = false
	%RetreatButton.visible = true

func gameDataChanged(property: String, old_value, new_value):
	match property:
		"game.phase":
			match new_value:
				CONST.PHASE_RETURN_HOME:
					GameWorld.expedition_tracker.finish()
					StageManager.startStage("stages/village/village")

func _process(delta: float) -> void :
	if Input.is_action_just_pressed("cheats") and OS.has_feature("editor"):
		$Canvas / CheatPanel.visible = not $Canvas / CheatPanel.visible
	if Input.is_key_pressed(KEY_R) and Data.of("game.phase") == CONST.PHASE_FIGHT:
		retreat()

func retreat():
	# Guard against double-trigger while the stage is transitioning away.
	if Data.of("game.phase") != CONST.PHASE_FIGHT:
		return
	$Dungeon.retreat_all()

func _on_retreat_button_pressed() -> void :
	retreat()

func open_pause_menu():
	var options = preload("res://systems/options/OptionsPanel.tscn").instantiate()
	$UI.add_child(options)

func handle_game_speed(stage: int):
	match stage:
		1: Engine.time_scale = 1.0
		2: Engine.time_scale = 2.0
		3: Engine.time_scale = 4.0
